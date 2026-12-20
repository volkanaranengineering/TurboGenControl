function native_tests
% Exercise the saved controller itself, bypassing no arithmetic in normal cases.
base=fileparts(mfilename('fullpath'));src=fullfile(base,'..','controllers200');addpath(src);
m='TG200_MPC';assert(~bdIsLoaded(m));load_system(m);
cl=onCleanup(@()close_system(m,0));ws=get_param(m,'ModelWorkspace');
s=[m '/MPC'];rows={};
taps={'Schedule/1','Schedule/2','Schedule/3','Schedule/4','Horizon/1','Horizon/2','Horizon/3','Optimizer/2','Gate rate/1','Gate bias/1','Integral/1'};
for i=1:numel(taps)
 name=sprintf('probe%d',i);
 add_block('built-in/ToWorkspace',[s '/' name],'VariableName',name,'SaveFormat','Timeseries','MaxDataPoints','inf');
 add_line(s,taps{i},[name '/1']);
end
for hot=0:1
 if hot,file='stress_setup.mat';tag='H';else,file='setup.mat';tag='C';end
 a=load(fullfile(src,file),'EM');p=a.EM;p.actualTau=.03;p.mode=1;p.h=(1:10)'*.005;p.rho=1e6;
 if ~hot,p.noisy=false;p.estimate=p.command;end
 p.decay=exp(-p.h/.03);
 for k=1:17
  b=p;r=b.n0;n=r;
  switch k
   case 1,label='trim';
   case 2,label='accelerate';n=r-100;
   case 3,label='decelerate';n=r+100;
   case 4,label='lower schedule';n=r-1250;
   case 5,label='upper schedule';n=r+1250;
   case 6,label='slow valve';b.actualTau=.06;r=r+120;
   case 7,label='zero drift';b.lin(:,2)=0;
   case 8,label='coincident poles';b.lin(:,2)=[-1/.03;0];
   case 9,label='near zero';b.lin(:,2)=[1e-12;0];
   case 10,label='near pole';b.lin(:,2)=[-1/.03+1e-12;0];
   case 11,label='NaN speed';n=NaN;
   case 12,label='Inf demand';r=Inf;
   case 13,label='overflow';b.lin(1,1)=1e300;
   case 14,label='below table';n=42659.99;
   case 15,label='above table';n=45540.01;
   case 16,label='first knot';n=42660;
   case 17,label='last knot';n=45540;
  end
  if ~hot && k>=14,continue,end
  Z=block_params(b,hot);assignin(ws,'Z',Z);
  set_param([m '/Reference'],'Value',num2str(r,17));set_param([m '/Speed'],'Value',num2str(n,17));
  o=sim(m,'ReturnWorkspaceOutputs','on','StopTime','0.0025');
  v=o.nativeValid.Data(1);d=reshape(o.nativeDiagnostics.Data,[],4);d=d(1,:);
  x=zeros(10,1);x(1)=b.fuel_initial;
  ref=mpc_sample(b,x,n,r,0,hot);
  err=0;
  if ref.rejected
   ok=~v && isnan(d(4)) && all(o.probe9.Data(:)==0) && all(o.probe10.Data(:)==0) && all(o.nativeFuel.Data(:)==x(1));
  else
   actual=[d o.nativeFuel.Data(1)];expected=[ref.raw ref.caps ref.cmd x(1)];
   for i=1:numel(taps)
    ts=o.get(sprintf('probe%d',i));y=reshape(ts.Data,numel(ts.Time),[]);actual=[actual y(1,:)];
   end
   expected=[expected ref.e ref.g ref.a ref.F exp(ref.a*b.h)' ref.L' ref.B' ref.S'*ref.S+b.rho ref.dx(1) ref.dx(2) 0];
   err=max(abs(actual-expected)./(1e-10+1e-9*abs(expected)));
   ok=v && all(isfinite(actual)) && err<=1;
  end
  record(label,ok,v,err);
 end
 for k=1:7
  b=p;
  switch k
   case 1,label='invalid lag';b.actualTau=0;
   case 2,label='invalid slew';b.fuel_rate_lbm_s2=-1;
   case 3,label='invalid fit';b.cf(1)=NaN;
   case 4,label='empty interval';b.fuel_min=.08;
   case 5,label='missing row';b.bounds(end,:)=[];
   case 6,label='shifted node';b.bounds(3,1)=b.bounds(3,1)+1;
   case 7,label='NaN cap';b.bounds(1,2)=NaN;
  end
  rejected=false;
  try,block_params(b,hot);catch ex,rejected=strcmp(ex.identifier,'MATLAB:assertion:failed');end
  record(['preflight ' label],rejected,~rejected,0);
  if ~hot && k==4,break,end
 end
end
T=cell2table(rows,'VariableNames',{'profile','stimulus','passed','valid','tolerance_ratio'});
writetable(T,fullfile(base,'native_tests.csv'));assert(all(T.passed));disp('NATIVE TESTS COMPLETE')
 function record(label1,ok1,v1,err1)
  fprintf('%s %s %d error %.5g\n',tag,label1,ok1,err1);
  rows(end+1,:)={tag,label1,double(ok1),double(v1),err1};
 end
end
