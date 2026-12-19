function calibrate200
out=fileparts(mfilename('fullpath'));addpath(out);
here=pwd;cl=onCleanup(@()cd(here));cd(fullfile(out,'../TG200'));
TurboGenerator_Dyn_setup_everything();
load('../mission30/TG200_init.mat','D','MWS','EM','EP');
A=readtable('../mission30/TG200_mission.csv'); A=A(219:259,:);
assert(isequal(A.time_s,(218:258)'));
pk=readtable('peaks.csv'); stress=readtable('peak_sensitivity.csv');
J=D.Jrotor_kgm2+D.Jmachine_kgm2;
p=EM;p.n0=A.speed_cmd_rpm(21);p.floor=15;p.limit=D.T4_limit_K;
X=[];Y=[];G=[];
for j=[1 21 41]
 d=D;d.T2_R=(A.ambient_C(j)+273.15)*1.8;d.P2=A.pressure_kPa(j)/6.894757293;
 d.Pa_psia=d.P2;d.delta_R=A.delta_ISA_C(j)*1.8;
 N=A.speed_cmd_rpm(j);
 for P=[200 190 180]
   [T,g,r]=trim_electric(N,P*1000,EP);
   net=g.shaft_W+shaft_loss_400(N,d);
   nc=N/sqrt(d.T2_R/518.67)/MWS.HPC.s_Nc;
   pc=1+(interp2(MWS.HPC.RlineVec,MWS.HPC.NcVec,MWS.HPC.PRArray,1.65,nc)-1)*MWS.HPC.s_PR;
   [z,c]=solvepoint([1.65;pc*(1-MWS.Burner.dP)*(1-MWS.Duct.dP)/1.024;.057],N,MWS,d,net,0);
   if j==1 && P==200
     MWS.Solve.NR_IC=[c.air_lbm_s;c.Rline;c.PRt];MWS.Solve.N_IC=N;
     EP.rated_initial_state=[T;EP.Vref;0;EP.Tcool_K+g.loss_W*EP.Rth_gen_K_W;EP.Tcool_K+r.loss_W*EP.Rth_rect_K_W];
     p.fuel_initial=z(3);D=d;
   end
   u=(P-190)/10;v=(N-p.n0)/125;
   X(end+1,:)=[1 u v u*u u*v v*v];Y(end+1,1)=z(3);
   [~,plus]=solvepoint(z,N,MWS,d,net,.001);
   [~,off]=solvepoint(z,N+25,MWS,d,net,eps);
   gain=@(a)(a.turbine_W-a.compressor_W-net)/(J*N*(2*pi/60)^2);
   sm=@(a)100*(interp1(pk.speed,pk.PR,a.C_NcMap)*a.air_lbm_s*.45359237*sqrt(d.T2_R/518.67)/(d.P2/14.695951)/interp1(pk.speed,pk.Wc,a.C_NcMap)/a.PRc-1);
   G(end+1,:)=[v gain(plus)/.001 gain(off)/25 c.T4_K (plus.T4_K-c.T4_K)/.001 sm(c) (sm(c)-sm(plus))/.001];
 end
end
disp(G);p.cf=X\Y;p.lin=[ones(9,1) G(:,1)]\G(:,2:3);
% Conservative local linear fuel ceilings from the least headroom at each trim.
p.capT=min(Y+(p.limit-10-G(:,4))./max(G(:,5),1));
p.capS=min(Y+(G(:,6)-p.floor-2)./max(G(:,7),1));
assert(min(p.capT,p.capS)>max(Y));
disp([p.capT p.capS]);disp(p.cf);disp(p.lin)
MWS.Solve.T=.0025;MWS.in.t_vec=0:40;MWS.in.Ndmd=A.speed_cmd_rpm';MWS.in.Alt=A.altitude_ft';MWS.in.SimTime=40;
p.command=[(0:40)' A.demand_kW*1000];EM=p;
save(fullfile(out,'setup.mat'),'A','D','EP','EM','MWS','pk','stress','G','X','Y');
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
