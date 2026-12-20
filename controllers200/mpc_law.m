function o=mpc_law(p,x,n,r,u,hot)
% Pure mode-1 transaction. Invalid commands must never reach the selector.
o=struct('rejected',true,'valid',false,'trip',true,'reason','INPUT', ...
 'cmd',NaN,'raw',NaN,'dx',zeros(10,1),'caps',[NaN NaN]);
if numel(x)~=10 || ~isscalar(n) || ~isscalar(r) || ~isscalar(u) || ...
 ~isreal([x(:);n;r;u]) || any(~isfinite([x(:);n;r;u])),return,end
o.reason='CONFIG';
tau=p.fuel_tau_s;lag=p.actualTau;R=p.fuel_rate_lbm_s2;h=p.h;
params=[tau;lag;R;p.n0;p.rho;p.fuel_min;p.fuel_max;p.cf(:);p.lin(:);h(:)];
if ~isreal(params) || any(~isfinite(params)) || min([tau lag R])<=0 || ...
 ~isequal(size(p.cf),[6 1]) || ~isequal(size(p.lin),[2 2]) || ...
 ~isequal(size(h),[10 1]) || any(h<=0) || any(diff(h)<=0) || p.rho~=1e6,return,end
if hot
 d=1000;grid=p.bounds;
 if ~isequal(size(grid),[33 4]) && ~isequal(size(grid),[33 3]),return,end
 if ~isreal(grid) || any(~isfinite(grid(:))) || any(abs(grid(:,1)-(42660:90:45540)')>1e-8),return,end
 o.reason='DOMAIN';
 if n<42660 || n>45540,return,end
 q=(n-42660)/90;j=min(32,floor(q)+1);
 caps=grid(j,2:3)+(q-j+1)*(grid(j+1,2:3)-grid(j,2:3));
else
 d=125;caps=[p.capS p.capT];
end
o.reason='BOUNDS';
if ~isreal(caps) || any(~isfinite(caps)) || min([caps p.fuel_max])<p.fuel_min,return,end
o.reason='ARITHMETIC';
e=r-n;v=(r-p.n0)/d;
phi=[1;u;v;u*u;u*v;v*v];ff=p.cf'*phi;
ab=[1 min(1,max(-1,(n-p.n0)/d))]*p.lin;
g=ab(1);a=ab(2);f=x(1);bias=x(2);
if any(~isfinite([e;phi;ff;g;a;1/tau])),return,end
% Integral kernel expm1(k*h)/k, with its analytic continuation at zero.
E=exp(a*h);k=a+1/tau;
if ~isfinite(k) || any(~isfinite([a*h;k*h;h/tau;E])),return,end
if a==0,L=h;else,L=expm1(a*h)/a;end
if k==0
 B=h.*exp(-h/tau);
elseif abs(k)*h(end)<.1
 B=exp(-h/tau).*expm1(k*h)/k;
else
 B=(E-exp(-h/tau))/k;
end
S=g*(L-B);
free=-E*e+g*B*(f-ff-bias);
if any(~isfinite([L;B;S;free])),return,end
Q=S'*S+p.rho;num=S'*free;
if ~isfinite(Q) || Q<1e6 || ~isfinite(num),return,end
raw=ff+bias-num/Q;
if ~isfinite(raw),return,end
cmd=max(p.fuel_min,min([raw p.fuel_max caps]));
slope=(cmd-f)/lag;
if ~isfinite(slope),return,end
dx=zeros(10,1);dx(1)=max(-R,min(R,slope));dx(2)=.00020*e;
lost=raw-f-lag*dx(1);
if ~isfinite(lost),return,end
if hot
 if abs(lost)>1e-10 && sign(lost)==sign(dx(2)),dx(2)=0;end
else
 dx(2)=dx(2)-10*lost;
end
if any(~isfinite(dx)),return,end
o=struct('rejected',false,'valid',true,'trip',false,'reason','OK', ...
 'cmd',cmd,'raw',raw,'dx',dx,'caps',caps,'F',ff,'g',g,'a',a, ...
 'e',e,'u',u,'S',S,'y',free,'B',B,'L',L);
end
