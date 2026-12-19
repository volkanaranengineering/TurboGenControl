function build_stress
out=fileparts(mfilename('fullpath'));addpath(out);here=pwd;cl=onCleanup(@()cd(here));cd(fullfile(out,'../TG200'));
TurboGenerator_Dyn_setup_everything();
load(fullfile(out,'setup.mat'));C=MWS.HPC;
D.T2_R=483.41;D.P2=6.759;D.Pa_psia=D.P2;D.delta_R=36;
disp([EP.rated_Nm EP.modulation_limit*EP.Vref/EP.Ke_LLpeak_V_rpm]);
rows=[];
% Synthesize common hot-altitude fuel bounds at 90 rpm spacing.
for nc=.948:.002:1.012
 N=nc*C.s_Nc*sqrt(D.T2_R/518.67);
 pr=interp1(C.NcVec,C.PRArray,nc);wc=interp1(C.NcVec,C.WcArray,nc)*.45359237;
 sm=100*(interp1(pk.speed,pk.PR,nc)*wc./pr/interp1(pk.speed,pk.Wc,nc)-1);
 R=interp1(sm,C.RlineVec,15.05);
 if isnan(R),continue,end
 c=atR(R,N,pr,C,MWS,D);
 assert(c.map_inside);
 % Below crossover T4 is unreachable before the surge guard. Use a
 % nonbinding sentinel there if the map ends before the T4 threshold.
 RT=R;ct=c;
 for j=1:10
   if abs(ct.T4_K-1349)<1e-5,break,end
   cp=atR(RT+.001,N,pr,C,MWS,D);
   RT=max(1,RT-.001*(ct.T4_K-1349)/(cp.T4_K-ct.T4_K));
   ct=atR(RT,N,pr,C,MWS,D);
   if RT==1 && ct.T4_K<1349,break,end
 end
 cap=ct.fuel_lbm_s;
 if RT==1 && ct.T4_K<1349,cap=EM.fuel_max;else,assert(abs(ct.T4_K-1349)<1e-4 && ct.map_inside);end
 rows(end+1,:)=[N c.fuel_lbm_s cap c.T4_K];
end
writetable(array2table(rows,'VariableNames',{'rpm','surge_cap_lbm_s','thermal_cap_lbm_s','T4_at_surge_K'}),fullfile(out,'stress_bounds.csv'));
p=EM;p.bounds=rows;p.n0=44000;p.start=43000;p.actualTau=p.fuel_tau_s;p.noisy=false;
J=D.Jrotor_kgm2+D.Jmachine_kgm2;X=[];Y=[];G=[];
for N=[43000 44000 45000]
 for P=[150 165+(N-43000)/200 180+(N-43000)/100]
  [T,g,r]=trim_electric(N,P*1000,EP);
  net=g.shaft_W+shaft_loss_400(N,D);
  disp([N P]);pr=interp1(C.NcVec,C.PRArray,N/45000);
  R=1.85;
  for it=1:12
   c=atR(R,N,pr,C,MWS,D);
   err=c.turbine_W-c.compressor_W-net;
   if abs(err)<.0001,break,end
   cp=atR(R+.001,N,pr,C,MWS,D);
   R=R-.001*err/(cp.turbine_W-cp.compressor_W-net-err);
  end
  assert(abs(err)<.0001 && c.map_inside);
  z=[R;c.PRt;c.fuel_lbm_s];
  if N==43000 && P==150
   MWS.Solve.NR_IC=[c.air_lbm_s;c.Rline;c.PRt];MWS.Solve.N_IC=N;
   EP.rated_initial_state=[T;EP.Vref;0;EP.Tcool_K+g.loss_W*EP.Rth_gen_K_W;EP.Tcool_K+r.loss_W*EP.Rth_rect_K_W];
   p.fuel_initial=z(3);
  end
  u=(P-175)/25;v=(N-p.n0)/1000;
  X(end+1,:)=[1 u v u*u u*v v*v];Y(end+1,1)=z(3);
  [~,plus]=solvepoint(z,N,MWS,D,net,.0003);
  [~,off]=solvepoint(z,N+25,MWS,D,net,eps);
  gain=@(a)(a.turbine_W-a.compressor_W-net)/(J*N*(2*pi/60)^2);
  G(end+1,:)=[v gain(plus)/.0003 gain(off)/25];
 end
end
p.cf=X\Y;p.lin=[ones(9,1) G(:,1)]\G(:,2:3);
disp([X(:,2:3) Y G]);disp(p.lin)
% Single mission, straight lines between knots.
K=[0 43000 150;1 43000 150;1.5 45000 170;5 45000 170;5.3 45000 200;7 45000 200;7.3 45000 150;9 45000 150;12 43000 150;15 43000 150];
t=(0:.0025:K(end,1))';A=interp1(K(:,1),K(:,2:3),t);
MWS.Solve.T=.0025;MWS.in.t_vec=K(:,1)';MWS.in.Ndmd=K(:,2)';MWS.in.Alt=20000*ones(size(K(:,1)'));MWS.in.SimTime=t(end);
p.command=[K(:,1) K(:,3)*1000];p.estimate=A(:,2);
EM=p;
writetable(array2table([t A 20000+0*t 20+0*t],'VariableNames',{'time_s','rpm_cmd','demand_kW','altitude_ft','ISA_offset_C'}),fullfile(out,'stress_cycle.csv'));
save(fullfile(out,'stress_setup.mat'),'MWS','EP','D','EM','pk','stress','K','G','X','Y');
end
function c=atR(R,N,pr,C,M,D)
base=interp1(C.RlineVec,pr,R)*(1-M.Burner.dP)*(1-M.Duct.dP);
x=[.02;.05];
for k=1:20
 [e,c]=cycle_400([R base/(1+x(1)) x(2)],N,M,D,0);
 if norm(e(1:2),inf)<1e-9,return,end
 for j=1:2
  u=x;u(j)=u(j)+1e-7;
  a=cycle_400([R base/(1+u(1)) u(2)],N,M,D,0);
  H(:,j)=(a(1:2)-e(1:2))/1e-7;
 end
 x=x-H\e(1:2);
end
error('R solve')
end
function [z,c]=solvepoint(z,N,M,d,L,df)
f=z(3)+df;
for i=1:20
 [e,c]=cycle_400(z,N,M,d,L);
 if df~=0,e(3)=z(3)-f;end
 if norm(e,inf)<1e-9,assert(c.map_inside);return,end
 for j=1:3
   y=z;y(j)=y(j)+1e-7;a=cycle_400(y,N,M,d,L);
   if df~=0,a(3)=y(3)-f;end
   H(:,j)=(a-e)/1e-7;
 end
 z=z-H\e;
end
error('Trim failed')
end
