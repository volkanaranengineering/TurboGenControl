function frame_tests
base=fileparts(mfilename('fullpath'));src=fullfile(base,'..','controllers200');addpath(src);
rows={};
for hot=0:1
 p=mpc_profile(src,hot);tag=char('C'+hot*5);
 if hot,P=175;rmin=43000;rmax=45000;lo=150;hi=200;
 else,P=190;rmin=p.n0-125;rmax=p.n0+125;lo=171;hi=210;end
 b=struct('n',p.n0,'r',p.n0,'P',P,'time',10000,'seq',10,'sync',true, ...
  'health',true(1,3),'reset',false,'protect',false,'profile',p, ...
  'x',[p.fuel_initial;0;p.n0;zeros(7,1)]);
 m=b;m.sync=false;
 [s,y]=mpc_frame([],m,10000,p);
 record('TS-10','not synchronized',~y.valid && ~y.trip && strcmp(s.mode,'INHIBIT'),y);
 b.time=12500;b.seq=11;
 [s,y]=mpc_frame(s,b,b.time,p);
 record('TS-10','warm start',y.valid && strcmp(s.mode,'RUN') && isfinite(y.cmd),y);
 b.time=17500;b.seq=12;
 for i=1:3
  names={'n','P','r'};field=names{i};
  trip('TH-02',['missing ' field],rmfield(b,field),1);
  m=b;m.health(i)=false;trip('TH-02',['unhealthy ' field],m,4);
  for val=[NaN -Inf Inf]
   m=b;m.(field)=val;trip('TH-02',sprintf('%s %g',field,val),m,4);
  end
 end
 for age=[-1 0 2499 2500 2501]
  m=b;m.time=b.time-age;
  [~,y]=mpc_frame(s,m,b.time,p);
  if age>=0 && age<=2500,ok=y.valid;else,ok=blocked(y,8);end
  record('TH-02',sprintf('age %d us',age),ok,y);
 end
 for seq=[10 11]
  m=b;m.seq=seq;trip('TH-02',sprintf('sequence %d',seq),m,8);
 end
 m=b;m.time=s.time;trip('TH-02','repeated timestamp',m,8);
 m=b;m.profile=mpc_profile(src,~hot);trip('TH-03','wrong profile',m,2);
 m=b;m.profile.units='kg/s';trip('TH-03','wrong units',m,2);
 m=b;m.profile.cf(1)=m.profile.cf(1)+1e-9;trip('TH-03','altered trim',m,2);
 m=b;m.profile.lin=m.profile.lin(:);trip('TH-03','wrong shape',m,2);
 if hot
  m=b;m.profile.bounds(end,:)=[];trip('TH-03','truncated grid',m,2);
  for n=[42659.99 45540.01]
   m=b;m.n=n;trip('TH-03',sprintf('speed %.2f',n),m,128);
  end
 end
 for val=[rmin-.01 rmax+.01]
  m=b;m.r=val;trip('TH-03',sprintf('reference %.2f',val),m,64);
 end
 for val=[lo-.01 hi+.01]
  m=b;m.P=val;trip('TH-03',sprintf('load %.2f',val),m,64);
 end
 for val=[rmin rmax]
  for power=[lo hi]
   m=b;m.r=val;m.P=power;[~,y]=mpc_frame(s,m,b.time,p);
   record('TH-03',sprintf('corner %.2f %.2f',val,power),y.valid,y);
  end
 end
 m=b;m.n=NaN;[t,y]=mpc_frame([],m,b.time,p);
 record('TS-10','invalid on startup',blocked(y,4),y);
 m=b;m.profile.hot=~p.hot;[~,y]=mpc_frame([],m,b.time,p);
 record('TS-10','wrong startup profile',blocked(y,2),y);
 % Logical watchdog clock, inject on either side of the next boundary.
 for phase=[-1 0 1]
  arrival=b.time+phase;deadline=2500*ceil(arrival/2500);
  for kind=1:3
   m=b;m.time=arrival;
   if kind==1,m.n=NaN;expected=4;
   elseif kind==2,m.x(2)=realmax;expected=128;
   else,m=[];expected=1;end
   [state,y]=mpc_frame(s,m,deadline,p);
   record('TS-11',sprintf('fault %d phase %+d delay %d us',kind,phase,deadline-arrival), ...
    blocked(y,expected) && strcmp(state.mode,'TRIP') && deadline-arrival<=2500,y);
  end
 end
 trip('TS-11','missed deadline',[],1);
 m=b;m.n=NaN;trip('TS-11','invalid data',m,4);
 m=b;m.x(2)=realmax;trip('TS-11','prediction overflow',m,128);
 m=b;m.x(2)=realmax;trip('TH-09','overflow before commit',m,128);
 % Faults downstream of the profile comparison, using a damaged local copy.
 for k=1:5
  a=p;
  if k==1,a.actualTau=0;elseif k==2,a.lin(1,1)=1e300;
  elseif k==3,a.fuel_min=.2;elseif k==4,a.cf(1)=NaN;else,a.cf(1)=realmax;end
  m=b;m.profile=a;
  [t,y]=mpc_frame(s,m,b.time,a);
  expected=128;if k==4,expected=2;end % NaN fails manifest equality before computation.
  record('TH-09',sprintf('internal arithmetic or calibration fault %d',k),blocked(y,expected) && strcmp(t.mode,'TRIP'),y);
 end
 m=b;m.profile.actualTau=0;trip('TH-09','invalid divisor',m,2);
 m=b;m.profile.fuel_min=.2;trip('TH-09','inverted interval',m,2);
 m=b;m.profile.cf(1)=NaN;trip('TH-09','invalid coefficient',m,2);
 m=b;m.health(2)=false;m.protect=true;m.reset=true;m.r=rmax;
 [t,y]=mpc_frame(s,m,m.time,p);
 record('TH-11','simultaneous faults',blocked(y,20),y);
 m=b;m.seq=13;m.time=20000;m.reset=true;m.n=NaN;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TH-11','preserve first mask',blocked(y,20),y);
 m=b;m.seq=14;m.time=22500;m.reset=true;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TS-12','held reset',blocked(y,20),y);
 m.seq=15;m.time=25000;m.reset=false;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TS-12','no reset',blocked(y,20),y);
 m.seq=16;m.time=27500;m.reset=true;m.sync=false;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TS-12','unsynchronized reset',blocked(y,20),y);
 m.seq=17;m.time=30000;m.sync=true;m.reset=false;
 [t,~]=mpc_frame(t,m,m.time,p);
 m.seq=18;m.time=32500;m.reset=true;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TH-11','inhibit on qualified reset',~y.valid && ~y.trip && strcmp(t.mode,'INHIBIT'),y);
 m.seq=19;m.time=35000;m.reset=false;
 [t,y]=mpc_frame(t,m,m.time,p);
 record('TS-12','fresh re-entry',y.valid && strcmp(t.mode,'RUN'),y);
 m=b;m.protect=true;m.reset=true;m.r=rmax;
 [t,y]=mpc_frame(s,m,m.time,p);
 record('TH-13','protect overrides demand',blocked(y,16),y);
 m.seq=13;m.time=20000;m.reset=false;m.protect=false;
 [~,y]=mpc_frame(t,m,m.time,p);
 record('TH-13','removal without reset',blocked(y,16),y);
 for e=[-100 0 100]
  m=b;m.r=m.n+e;[~,y]=mpc_frame(s,m,m.time,p);
  % Independent cost using the augmented continuous state transition matrix.
  g=p.lin(1,1);a=p.lin(1,2);tau=p.fuel_tau_s;v=e/(125+875*hot);
  F=p.cf(1)+p.cf(3)*v+p.cf(6)*v^2;A=[a g 0;0 -1/tau 1/tau;0 0 0];
  pairs=zeros(10,2);
  for i=1:10
   T=expm(A*i*.005);pairs(i,:)=[T(1,1:2)*[-e;m.x(1)-F] T(1,3)];
  end
  delta=[pairs(:,2);1000]\[-pairs(:,1);0];
  record('TH-05',sprintf('error %d expected %.15g',e,F+delta),y.valid && abs(y.raw-F-delta)<1e-10,y);
 end
end
writetable(cell2table(rows,'VariableNames',{'profile','test','vector','passed','valid','trip','mask','detail','raw','command'}),fullfile(base,'frames.csv'));
disp('FRAMES COMPLETE')
 function trip(id,note,msg,mask)
  [state,out]=mpc_frame(s,msg,b.time,p);
  record(id,note,blocked(out,mask) && strcmp(state.mode,'TRIP'),out);
 end
 function record(id,note,ok,out)
  rows(end+1,:)={tag,id,note,double(ok),double(out.valid),double(out.trip),out.mask,out.detail,out.raw,out.cmd};
 end
end
function ok=blocked(y,mask)
ok=y.trip && ~y.valid && y.mask==mask && isnan(y.cmd) && all(y.dx==0);
end
