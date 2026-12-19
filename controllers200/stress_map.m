function stress_map
out=fileparts(mfilename('fullpath'));addpath(out);here=pwd;cl=onCleanup(@()cd(here));cd(fullfile(out,'../TG200'));
TurboGenerator_Dyn_setup_everything();
load(fullfile(out,'setup.mat'));C=MWS.HPC;
D.T2_R=483.41;D.P2=6.759;D.Pa_psia=D.P2;D.delta_R=36;
disp([EP.rated_Nm EP.modulation_limit*EP.Vref/EP.Ke_LLpeak_V_rpm]);
rows=[];
for nc=.88:.01:1.02
 N=nc*C.s_Nc*sqrt(D.T2_R/518.67);
 pr=interp1(C.NcVec,C.PRArray,nc);wc=interp1(C.NcVec,C.WcArray,nc)*.45359237;
 sm=100*(interp1(pk.speed,pk.PR,nc)*wc./pr/interp1(pk.speed,pk.Wc,nc)-1);
 R=interp1(sm,C.RlineVec,15);
 if isnan(R),continue,end
 c=atR(R,N,pr,C,MWS,D);
 rows(end+1,:)=[nc N R c.fuel_lbm_s c.T4_K c.T_NcMap c.PRt (c.turbine_W-c.compressor_W)/1e3 c.map_inside];
end
format short g;disp(rows);save(fullfile(out,'boundary.mat'),'rows');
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
