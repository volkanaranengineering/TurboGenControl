function z=block_params(p,hot)
% Prepare fixed tables for native blocks. Reject malformed data before sim.
assert(p.mode==1 && isscalar(hot) && ismember(hot,[0 1]));
assert(isequal(size(p.lin),[2 2]) && isequal(size(p.cf),[6 1]));
assert(numel(p.h)==10 && all(diff(p.h)>0) && p.h(1)>0 && p.rho==1e6);
z.h=p.h(:);z.tau=p.fuel_tau_s;z.lag=p.actualTau;z.R=p.fuel_rate_lbm_s2;
z.lo=p.fuel_min;z.hi=p.fuel_max;z.f0=p.fuel_initial;z.n0=p.n0;
z.cf=p.cf;z.lin=p.lin;z.rho=p.rho;z.hot=double(hot);
assert(min([z.tau z.R z.lag])>0 && z.f0>=z.lo && z.f0<=z.hi);
z.grid=(42660:90:45540)';
if hot
 assert(isequal(size(p.bounds),[33 4]) || isequal(size(p.bounds),[33 3]));
 assert(isreal(p.bounds) && all(isfinite(p.bounds(:))) && max(abs(p.bounds(:,1)-z.grid))<=1e-8);
 z.caps=p.bounds(:,2:3);z.d=1000;z.center=175;z.scale=25;
 z.t=(0:6000)'/400;z.kw=p.estimate(:);z.nt=[0;15];z.noise=[0;0];
else
 z.caps=repmat([p.capS p.capT],33,1);z.d=125;z.center=190;z.scale=10;
 z.t=(0:40)';z.kw=p.estimate(:,2)/1000;z.nt=[0;40];z.noise=[0;0];
 if p.noisy,z.nt=(0:16000)'/400;z.noise=p.noise(:);end
end
assert(numel(z.kw)==numel(z.t) && numel(z.noise)==numel(z.nt));
assert(all(z.caps(:)>=z.lo));
for c=fieldnames(z)'
 v=z.(c{1});assert(isreal(v) && all(isfinite(v(:))));
end
end
