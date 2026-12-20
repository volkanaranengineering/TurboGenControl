function p=mpc_profile(folder,hot)
% Construct reference data from the configuration-controlled local setup.
if hot,file='stress_setup.mat';else,file='setup.mat';end
q=load(fullfile(folder,file),'EM');a=q.EM;
p.hot=logical(hot);p.units='rpm,kW,lbm/s,us';p.n0=a.n0;
p.cf=a.cf;p.lin=a.lin;p.fuel_tau_s=a.fuel_tau_s;p.actualTau=a.fuel_tau_s;
p.fuel_min=a.fuel_min;p.fuel_max=a.fuel_max;p.fuel_rate_lbm_s2=a.fuel_rate_lbm_s2;
p.rho=1e6;p.h=(1:10)'*.005;p.fuel_initial=a.fuel_initial;
if hot,p.bounds=a.bounds;else,p.capT=a.capT;p.capS=a.capS;end
end
