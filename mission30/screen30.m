function screen30(k)
% Run from mission30 in a fresh MATLAB session for each design.
assert(ismember(k,[200 400]));
out=fileparts(mfilename('fullpath'));
here=pwd; restore=onCleanup(@()cd(here));
cd(fullfile(out,'..',sprintf('TG%d',k)));
TurboGenerator_Dyn_setup_everything();
b=load('final_design.mat'); p=b.EP; M=b.MWS; d=b.D;
assert(d.electrical_W==k*1000);
t=(0:1800)';
h=interp1([0 180 660 1140 1500 1590 1740 1800],[0 0 20000 20000 2000 5000 0 0],t);
grid=0:5000:20000;
delta=interp1(grid,[0 4 8 14 20],h);
temp=interp1(grid,[518.67 500.84 483.03 465.22 447.41],h)+1.8*delta;
pressure=interp1(grid,[14.696 12.228 10.108 8.297 6.759],h);
% Each pair is elapsed seconds and percent of rated bus demand.
knots=[
0 50;30 50;35 65;50 65;55 50;69 50;75 78;83 78;90 55;110 55;114 70;124 70;130 60;145 60;155 100;180 100
220 100;224 90;252 90;255 100;310 100;318 80;336 80;341 95;380 95;384 85;410 85;415 100;460 100;466 88;480 88;483 98;535 98;540 83;560 83;564 95;620 95;624 100;660 100
690 100;700 72;740 72;744 88;755 88;761 65;785 65;790 80;820 80;825 60;835 60;843 90;870 90;876 70;900 70;906 100;930 100;932 90;936 90;938 100;955 100;965 55;980 55;985 75;1020 75;1025 92;1045 92;1052 68;1090 68;1094 85;1120 85;1126 70;1140 70
1147 50;1180 50;1186 75;1198 75;1204 55;1240 55;1245 70;1270 70;1275 50;1315 50;1321 80;1330 80;1336 60;1370 60;1375 50;1400 50;1405 72;1425 72;1430 55;1470 55;1476 70;1490 70;1500 100
1550 100;1555 90;1580 90;1590 65;1620 65;1624 50;1645 50;1651 75;1665 75;1671 55;1700 55;1705 70;1720 70;1725 50;1750 50;1755 65;1765 65;1770 50;1800 50];
pct=interp1(knots(:,1),knots(:,2),t);
assert(all(pct>=50 & pct<=100) && max(abs(diff(pct)))<=5.001);
f=max(.90,(d.sea_nc+(1-d.sea_nc)*h/20000).*sqrt(temp/b.D.T2_R));
rpm=d.N_rpm*f;
A=table(t,h,temp/1.8-273.15,delta,pressure*6.894757293,pct,k*pct/100,rpm,...
 'VariableNames',{'time_s','altitude_ft','ambient_C','delta_ISA_C','pressure_kPa','load_pct','demand_kW','speed_cmd_rpm'});
name=fullfile(out,sprintf('TG%d',k));
writetable(A,[name '_mission.csv']);
z=[2;.6;1]; rows=zeros(numel(t),10);
for i=1:numel(t)
 if i>1 && h(i)==h(i-1) && pct(i)==pct(i-1)
    rows(i,:)=rows(i-1,:);continue
 end
 d.delta_R=1.8*delta(i);d.T2_R=temp(i);d.P2=pressure(i);d.Pa_psia=d.P2;
 N=rpm(i);P=A.demand_kW(i)*1000;
 [T,g,r]=trim_electric(N,P,p);
 net=g.shaft_W+shaft_loss_400(N,d);
 fun=@(u)point(u,N,M,d,net);
 for it=1:15
   [e,c]=fun(z);
   if norm(e,inf)<1e-8,break,end
   J=zeros(3);step=[1e-5 1e-5 1e-7];
   for j=1:3
     u=z;u(j)=u(j)+step(j);J(:,j)=(fun(u)-e)/step(j);
   end
   stepZ=J\e;
   for a=0:10
     trial=z-stepZ/2^a;
     if trial(1)>1 && trial(1)<3 && all(trial(2:3)>.01) && norm(fun(trial),inf)<norm(e,inf),break,end
   end
   assert(a<10,'Newton failed at %d s',t(i));z=trial;
 end
 x=[T;p.Vref;0;p.Tcool_K+g.loss_W*p.Rth_gen_K_W;p.Tcool_K+r.loss_W*p.Rth_rect_K_W];
 [y,dx]=tg400_core(N,P,x,p);
 ok=norm(e,inf)<1e-7 && norm(dx,inf)<1e-5 && c.map_inside && ~y(27) && y(31) && ...
    c.T4_K<1350 && f(i)*d.maxTip<=700 && abs(y(2)-P)<.01 && c.exhaust_Pt_psia>d.P2 && c.fuel_lbm_s>0;
 rows(i,:)=[c.fuel_lbm_s*.45359237*3600 c.T4_K c.compressor_W/1000 c.turbine_W/1000 g.Iline_rms c.Rline c.C_NcMap c.T_NcMap norm(e,inf) ok];
 if ~ok,disp(rows(i,:));error('Failed at %d s',t(i));end
 if i==1
    M.Solve.NR_IC=[c.air_lbm_s;c.Rline;c.PRt];M.Solve.N_IC=N;
    M.in.t_vec=t';M.in.Ndmd=rpm';M.in.Alt=h';M.in.SimTime=t(end);
    EM=b.EM;EM.fuel_initial=c.fuel_lbm_s;EM.command=[t A.demand_kW*1000];
    p.rated_initial_state=x; MWS=M; EP=p; D=d;
    save([name '_init.mat'],'MWS','EM','EP','D');
 end
end
B=array2table(rows,'VariableNames',{'fuel_kg_h','T4_K','compressor_kW','turbine_kW','line_A','Rline','C_Nc','T_Nc','residual','valid'});
writetable([A(:,1) B],[name '_steady.csv']);
fprintf('TG%d %.4f kWh %.4f kg %.2f K\n',k,trapz(t,A.demand_kW)/3600,trapz(t,B.fuel_kg_h)/3600,max(B.T4_K));
end

function [e,c]=point(z,N,M,D,net)
  nc=N/sqrt(D.T2_R/518.67)/M.HPC.s_Nc;
  pr=1+(interp2(M.HPC.RlineVec,M.HPC.NcVec,M.HPC.PRArray,z(1),nc)-1)*M.HPC.s_PR;
  pt=pr*(1-M.Burner.dP)*(1-M.Duct.dP)/(1+.04*z(2));
  [e,c]=cycle_400([z(1) pt z(3)*D.fuel_lbm_s],N,M,D,net);
 end

