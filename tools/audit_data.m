function audit_data
root=fileparts(fileparts(mfilename('fullpath')));here=pwd;restore=onCleanup(@()cd(here));
cd(fullfile(root,'controllers200'));addpath(pwd);
S=readtable('six_cases.csv');U=readtable('six_tuning.csv');H=readtable('stress_results.csv');
assert(height(S)==54&&height(U)==18&&height(H)==3);
for i=1:72
 if i<=54,b=S(i,:);else,b=U(i-54,:);end
 m=b.mode;j=b.trial;sc=b.case_id;
 if sc==0 && m<4,file=sprintf('run%d_%d.mat',m,j);else,file=case_file(m,j,sc);end
 q=load(file);z=q.trace;e=z(:,4)-z(:,3);
 assert(size(z,1)==16001 && max(abs(e-z(:,5)))<1e-7 && abs(sqrt(mean(e.^2))-b.RMSE_rpm)<1e-7 && abs(max(abs(e))-b.peak_rpm)<1e-7);
 assert(abs(max(z(:,7))-b.max_T4_K)<1e-6 && abs(min(z(:,8))-b.min_margin_pct)<1e-6 && abs(min(z(:,9))-b.min_alt_pct)<1e-6);
 if i<=54
  g=U(U.mode==m & U.pass==1,:);[~,k]=min(g.RMSE_rpm);assert(g.trial(k)==j);
 end
end
ids=[1 3 4];pilot=[];
for i=1:3
 name=sprintf('stress%d.mat',ids(i));q=load(name);z=q.trace;e=z(:,4)-z(:,3);
 assert(size(z,1)==6001 && abs(max(abs(e))-H.peak_abs_rpm(i))<1e-6 && abs(sqrt(mean(e.^2))-H.RMSE_rpm(i))<1e-6);
 assert(abs(max(z(:,7))-H.max_T4_K(i))<1e-6 && abs(min(z(:,8))-H.min_margin_pct(i))<1e-6);
 u=z(1:end-1,14);s=z(1:end-1,15);t=z(1:end-1,16);
 assert(abs(sum(u>s+1e-9&s<t)/400-H.surge_active_s(i))<1e-9 && abs(sum(u>t+1e-9&t<s)/400-H.thermal_active_s(i))<1e-9);
 q=load(fullfile('stress_pilot',name));z=q.trace;
 pilot=[pilot;ids(i) sqrt(mean(z(:,5).^2)) max(abs(z(:,5))) max(z(:,4)) z(end,5) min(z(:,8)) max(z(:,7))];
end
writetable(array2table(pilot,'VariableNames',{'mode','RMSE','peak','max_speed','end_error','min_sm','T4'}),'pilot.csv');
v=[];
for j=1:3
 a=load(case_file(2,j,3));v=[v a.trace(:,5)];assert(abs(sqrt(mean(v(:,j).^2))-readlag(j))<1e-6)
end
writetable(array2table([a.trace(:,1) v],'VariableNames',{'mission_s','low','middle','high'}),'lag_traces.csv');
for file={'setup.mat','stress_setup.mat'}
 a=load(file{1});disp(file);format long g;disp(a.EM.cf');disp(a.EM.lin);disp([a.D.Jrotor_kgm2 a.D.Jmachine_kgm2 a.EM.fuel_min a.EM.fuel_max a.EM.fuel_rate_lbm_s2]);disp(a.MWS.Burner.LHV)
end
cd(fullfile(root,'mission30'));b=load('TG200_dynamic.mat');assert(numel(b.t)==720001);
disp([max(b.T4_K) trapz(b.t,b.fuel_kg_s) trapz(b.t,b.load_kW)/3600]);
disp('Study audit passed')
end
function r=readlag(j)
a=readtable('lag_check.csv');r=a.RMSE_rpm(a.mode==2&a.trial==j);
end
