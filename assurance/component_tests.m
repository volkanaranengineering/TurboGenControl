function component_tests
% Exercise extracted S-function statements without modifying model sources.
base=fileparts(mfilename('fullpath'));src=fullfile(base,'..','controllers200');
tmp=tempname;mkdir(tmp);addpath(tmp);cleanup=onCleanup(@()rmpath(tmp));
rows={};
for hot=0:1
 if hot,tag='H';file='stress_speed.m';setup='stress_setup.mat';d=1000;P=175;scale=25;
 else,tag='C';file='six_speed.m';setup='setup.mat';d=125;P=190;scale=10;end
 s=fileread(fullfile(src,file));s=strrep(s,char(13),'');
 addpath(src);
 % Inject only into a disposable copy. Normal and fault cases call production code.
 body=fileread(fullfile(src,'mpc_law.m'));
 body=strrep(body,'mpc_law(p,x,n,r,u,hot)','probe_law(p,x,n,r,u,hot,inject)');
 body=strrep(body,'Q=S''*S',sprintf('if isfield(inject,''S''),S=inject.S;free=inject.y;end\nQ=S''*S'));
 body=strrep(body,'if ~isfinite(Q)',sprintf('if isfield(inject,''Q''),Q=inject.Q;end\nif ~isfinite(Q)'));
 body=strrep(body,'cmd=max(',sprintf('if isfield(inject,''raw''),raw=inject.raw;end\ncmd=max('));
 body=strrep(body,'if abs(lost)',sprintf('if isfield(inject,''lost''),lost=inject.lost;end\nif abs(lost)'));
 fid=fopen(fullfile(tmp,'probe_law.m'),'w');fprintf(fid,'%s',body);fclose(fid);
 init=extractBefore(extractAfter(s,'function init(b)'),sprintf('\nend'));
 fid=fopen(fullfile(tmp,['init' tag '.m']),'w');fprintf(fid,'function x=init%s(b)\n%s\nx=b.ContStates.Data;\n',tag,init);fclose(fid);
 rehash
 q=load(fullfile(src,setup));p=q.EM;p.mode=1;p.actualTau=p.fuel_tau_s;
 if ~hot,p.start=q.A.speed_cmd_rpm(1);p.estimate=p.command;p.noisy=false;end
 p.h=(1:10)'*.005;p.rho=1e6;p.decay=exp(-p.h/p.fuel_tau_s);
 b.DialogPrm.Data=p;b.ContStates.Data=nan(10,1);b.CurrentTime=0;
 b.ContStates.Data=(1:10)';x=feval(['init' tag],b);check(1,isequal(x,[p.fuel_initial;0;p.start;zeros(7,1)]),'nonzero prefill');b.ContStates.Data=nan(10,1);
 x=feval(['init' tag],b);check(1,isequal(x,[p.fuel_initial;0;p.start;zeros(7,1)]),'NaN prefill');
 b.ContStates.Data=x;b.InputPort(1).Data=p.n0;b.InputPort(2).Data=p.n0;
 run=@(v)mpc_sample(v.DialogPrm.Data,v.ContStates.Data,v.InputPort(2).Data,v.InputPort(1).Data,v.CurrentTime,hot);
 inj=@(v,i)probe_law(v.DialogPrm.Data,v.ContStates.Data,v.InputPort(2).Data,v.InputPort(1).Data,getfield(run(v),'u'),hot,i);
 if hot,t=(0:6000)'*.0025;loads=p.estimate;else,t=(0:40)';loads=p.estimate(:,2)/1000;end
 ok=true;
 for time=[-1;0;t(1:end-1)+diff(t)/2;t(end);t(end)+1]'
  b.CurrentTime=time;o=run(b);ok=ok && closeval(o.u,(interp1(t,loads,min(t(end),max(0,time)))-P)/scale);
 end
 c=b;c.CurrentTime=.001;o=run(c);if hot,c.DialogPrm.Data.estimate(3:end)=0;else,c.DialogPrm.Data.estimate(3:end,2)=0;end;other=run(c);ok=ok && o.raw==other.raw;
 check(2,ok,'all midpoints and endpoints including out-of-time queries');b.CurrentTime=0;
 ok=true;
 for u=[-1 0 .5 1]
  for v=[-1 -.25 0 1]
   c=b;c.InputPort(1).Data=p.n0+d*v;
   if hot,c.DialogPrm.Data.estimate(:)=P+scale*u;else,c.DialogPrm.Data.estimate(:,2)=1000*(P+scale*u);end
   for cf=[eye(6) p.cf]
    c.DialogPrm.Data.cf=cf;o=run(c);ok=ok && closeval(o.F,[1 u v u^2 u*v v^2]*cf);
   end
  end
 end
 check(3,ok,'112 basis and fitted trim vectors');
 ok=true;
 for k=[-2 -1.25 -1 0 1 1.25 2]
  c=b;c.InputPort(2).Data=p.n0+k*d;o=run(c);
  if hot && abs(k)==2,ok=ok && blocked(o);continue,end;ok=ok && o.e==-k*d && closeval([o.g o.a],[1 sign(k)]*p.lin);
 end
 check(4,ok,'seven schedule points including domain checks');
 check(5,closeval(p.decay,exp(-(1:10)'/6)) && p.fuel_tau_s==.03,'fixture horizon and decay');
 tau=.03;
 for a=[-5 1 0 -1/tau 1e-12 -1/tau+1e-12 -1e-12 -1/tau-1e-12 1e-8 -1e-8 -1/tau+1e-8 -1/tau-1e-8]
  c=b;c.DialogPrm.Data.lin=[1e5 a;0 0];o=run(c);
  L=zeros(10,1);B=L;
  for i=1:10
   h=p.h(i);L(i)=integral(@(t)exp(a*(h-t)),0,h);B(i)=integral(@(t)exp(a*(h-t)-t/tau),0,h);
  end
  if any(~isfinite([o.L;o.B])),err=Inf;else,err=max(abs([o.L-L;o.B-B]));end
  check(6+(a~=-5 && a~=1),closeval(L,o.L)&&closeval(B,o.B),sprintf('a=%.16g max error %.6g',a,err));
 end
 ok=true;
 for e=[-50 50]
  for z=[-.001 .001]
   c=b;c.DialogPrm.Data.lin=[1e5 -2;0 0];c.InputPort(1).Data=p.n0+e;o=run(c);c.ContStates.Data(1)=o.F+z;o=run(c);
   for i=1:10
    A=expm([-2 1e5 0;0 -1/tau 1/tau;0 0 0]*p.h(i));
    ok=ok && closeval(A(1,1:2)*[-e;z],o.y(i)) && closeval(A(1,3),o.S(i));
   end
  end
 end
 check(8,ok,'40 matrix exponential comparisons');
 item.S=1000*ones(10,1);item.y=-ones(10,1);o=inj(b,item);ok=closeval(o.raw-o.F,1/1100);
 item.S(:)=0;o=inj(b,item);check(9,ok && o.raw==o.F,'constant and zero sensitivity');
 if ~hot
  G=q.G;Y=q.Y;
  check(10,closeval(p.capS,min(Y+(G(:,6)-17)./max(G(:,7),1))) && closeval(p.capT,min(Y+(1340-G(:,4))./max(G(:,5),1))),'nine trim minima');
 else
  ok=true;
  for n=42660:45:45540
   c=b;c.InputPort(2).Data=n;o=run(c);ok=ok && closeval(o.caps,interp1((42660:90:45540)',p.bounds(:,2:3),n));
  end
  check(11,ok,'33 knots and 32 midpoints');
  for n=[42659.99 45540.01]
   c=b;c.InputPort(2).Data=n;o=run(c);check(12,blocked(o),sprintf('n=%.2f returned command %.9g reason %s',n,o.cmd,o.reason));
  end
 end
 ok=true;
 for pair=[.04 .05;.05 .04;.04 .04;.1 .1]'
  c=b;c.DialogPrm.Data.fuel_min=.015;c.DialogPrm.Data.fuel_max=.09;
  if hot,c.DialogPrm.Data.bounds(:,2:3)=repmat(pair',33,1);else,c.DialogPrm.Data.capS=pair(1);c.DialogPrm.Data.capT=pair(2);end
  for edge=[.015 .04 .05 .09]
   for raw=edge+[-1e-6 0 1e-6]
    o=inj(c,struct('raw',raw));ok=ok && closeval(o.cmd,median([.015 raw min([pair;.09])]));
   end
  end
 end
 check(13,ok,'48 feasible projections');
 if hot,c.DialogPrm.Data.bounds(:,2)=.014;else,c.DialogPrm.Data.capS=.014;end
 o=run(c);check(13,blocked(o),sprintf('infeasible interval returned %.6f reason %s',o.cmd,o.reason));
 R=p.fuel_rate_lbm_s2;ok=true;
 for lag=[.03 .06]
  c=b;c.DialogPrm.Data.actualTau=lag;c.ContStates.Data(1)=.035;
  for k=[-2 -1 -.5 0 .5 1 2]
   o=inj(c,struct('raw',.035+k*R*lag));ok=ok && closeval(o.dx(1),R*median([-1 k 1]));
  end
 end
 check(14,ok,'14 valve slope tests');
 ok=true;
 for e=[-10 0 10]
  for lag=[.03 .06]
   c=b;c.InputPort(1).Data=p.n0+e;c.DialogPrm.Data.actualTau=lag;c.ContStates.Data(1)=.035;
   if hot
    for loss=[0 -1e-10 1e-10 -1.01e-10 1.01e-10]
     o=inj(c,struct('lost',loss));expected=.0002*e;
     if abs(loss)>1e-10 && sign(loss)==sign(e),expected=0;end
     ok=ok && closeval(o.dx(2),expected);
    end
   else
    for loss=[0 -.001 .001]
     o=inj(c,struct('raw',.035+sign(loss)*lag*R+loss));ok=ok && closeval(o.dx(2),.0002*e-10*loss);
    end
   end
  end
 end
 check(15+hot,ok,'anti-windup signs and boundaries');
 o=inj(b,struct('Q',999999));check(18,blocked(o),'Q below regularizer');
 o=inj(b,struct('Q',1e6,'S',zeros(10,1),'y',ones(10,1)));check(18,o.valid && o.raw==o.F,'Q at lower bound');
 c=b;c.DialogPrm.Data.actualTau=0;o=run(c);
 check(18,blocked(o),sprintf('zero actual lag yielded rate %.8g reason %s',o.dx(1),o.reason));
 c=b;c.DialogPrm.Data.lin(1,1)=Inf;o=run(c);
 check(18,blocked(o),sprintf('infinite gain yielded raw %.8g reason %s',o.raw,o.reason));
for fault=1:6
  c=b;
  switch fault
   case 1,c.InputPort(2).Data=NaN;id=2;note='NaN speed';
   case 2,c.InputPort(1).Data=Inf;id=2;note='Inf reference';
   case 3,c.DialogPrm.Data.actualTau=-.03;id=18;note='negative lag';
   case 4,c.DialogPrm.Data.fuel_rate_lbm_s2=0;id=18;note='zero rate';
   case 5,c.DialogPrm.Data.fuel_rate_lbm_s2=-.01;id=18;note='negative rate';
   case 6,c.DialogPrm.Data.lin(1,1)=1e300;id=18;note='squared sensitivity overflow';
  end
  o=run(c);
  check(id,blocked(o),sprintf('%s raw %.7g cmd %.7g reason %s',note,o.raw,o.cmd,o.reason));
  if fault<3,rows{end,2}='TH-02';end
 end
 if hot
  for fault=1:4
   c=b;
   switch fault
    case 1,c.DialogPrm.Data.bounds(3,:)=p.bounds(2,:);note='duplicate node';
    case 2,c.DialogPrm.Data.bounds(4,:)=[];note='missing node';
    case 3,c.DialogPrm.Data.bounds(6,1)=p.bounds(6,1)+1;note='wrong spacing';
    case 4,c.DialogPrm.Data.bounds(15,2)=NaN;note='NaN cap';
   end
   o=run(c);check(12,blocked(o),sprintf('%s cmd %.8g reason %s',note,o.cmd,o.reason));
  end
  s=strrep(fileread(fullfile(src,'stress_report.m')),'assert(any(surge) && any(thermal));','');
  fid=fopen(fullfile(tmp,'flags_probe.m'),'w');
  fprintf(fid,'function [surge,thermal,low,hot,dt,ds]=flags_probe(u,fs,ft,S,T,t)\ne=0;surge=%s\ndt=dur(hot);ds=dur(low);\n',extractBefore(extractAfter(s,'surge='), 'rows(i,:)'));
  fclose(fid);rehash
  t=(0:3)'*.0025;S=[15;14.99;15;14];T=[1350;1351;1349;1352];ok=true;
  for caps=[.04 .05;.05 .04;.04 .04]'
   for delta=[0 .9e-9 1.1e-9]
    [sg,th,lo,hi,dt,ds]=flags_probe(min(caps)+delta,caps(1),caps(2),S,T,t);
    ok=ok && sg==(delta>1e-9 && caps(1)<caps(2)) && th==(delta>1e-9 && caps(2)<caps(1));
   end
  end
  check(17,ok,'nine tie and excess vectors');
  check(19,isequal(lo,logical([0;1;0;1])) && isequal(lo,hi) && dt==.0025 && ds==.0025,'equality and terminal interval');
 end

end
writetable(cell2table(rows,'VariableNames',{'profile','test','passed','observation'}),fullfile(base,'components.csv'));
disp('COMPONENTS COMPLETE')
 function check(id,pass,note)
  rows(end+1,:)={tag,sprintf('TM-%02d',id),double(pass),note};
 end
end
function ok=blocked(o)
ok=o.rejected && o.trip && ~o.valid && isnan(o.cmd) && all(o.dx==0) && ~strcmp(o.reason,'OK');
end
function ok=closeval(x,y)
ok=all(isfinite(x(:))) && all(abs(x(:)-y(:))<=1e-10+1e-9*abs(y(:)));
end
