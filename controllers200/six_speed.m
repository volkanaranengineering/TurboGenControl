function six_speed(b)
b.NumDialogPrms=1;b.NumInputPorts=2;b.NumOutputPorts=1;
b.SetPreCompInpPortInfoToDynamic;b.SetPreCompOutPortInfoToDynamic;
for k=1:2,b.InputPort(k).Dimensions=1;b.InputPort(k).DirectFeedthrough=false;end
b.OutputPort(1).Dimensions=1;b.NumContStates=10;b.SampleTimes=[0 0];b.SimStateCompliance='DefaultSimState';
b.RegBlockMethod('InitializeConditions',@init);b.RegBlockMethod('Outputs',@out);b.RegBlockMethod('Derivatives',@deriv);
end
function init(b)
p=b.DialogPrm(1).Data;b.ContStates.Data=[p.fuel_initial;0;p.start;0;zeros(6,1)];
end
function out(b)
b.OutputPort(1).Data=b.ContStates.Data(1);
end
function deriv(b)
p=b.DialogPrm(1).Data;x=b.ContStates.Data;
r=b.InputPort(1).Data;n=b.InputPort(2).Data;e=r-n;
% Same current power request as the generator. No future power samples used.
t=min(40,max(0,b.CurrentTime));j=min(39,floor(t))+1;
u=(p.estimate(j,2)+(t-j+1)*(p.estimate(j+1,2)-p.estimate(j,2))-190000)/10000;
if p.noisy
 q=min(16000,t*400);ii=min(15999,floor(q))+1;
 n=n+p.noise(ii)+(q-ii+1)*(p.noise(ii+1)-p.noise(ii));e=r-n;
end
v=(r-p.n0)/125;phi=[1;u;v;u*u;u*v;v*v];
ff=p.cf'*phi;f=x(1);tau=p.fuel_tau_s;
ab=[1 min(1,max(-1,(n-p.n0)/125))]*p.lin;
g=ab(1);a=ab(2);dx=zeros(10,1);
switch p.mode
 case 1
  % Frozen linear model, 10 predictions, one held input. Exact valve lag.
  h=p.h;L=(exp(a*h)-1)./a;
  B=(exp(a*h)-p.decay)/(a+1/tau);
  S=g*(L-B);bias=x(2);
  free=-exp(a*h)*e+g*B*(f-ff-bias);
  % Scalar convex QP regularized toward trim+bias, projected below.
  raw=ff+bias-(S'*free)/(S'*S+p.rho);
  dx(2)=.00020*e;
 case 2
  % Normalized gradient adaptation of all six quadratic coefficients.
  raw=ff+x(5:10)'*phi+p.k*e;
  dx(5:10)=phi*(p.gamma*e/(phi'*phi))-.02*x(5:10);
 case 3
  % Filtered inverse shaft dynamics: estimate additive fuel disturbance.
  dx(3)=(n-x(3))/p.tf;dx(4)=(f-ff-x(4))/p.tf;
  d=(dx(3)+a*e)/g-x(4);
  raw=ff+p.k*e+x(2)-d;
  dx(2)=p.ki*e;
 otherwise
  [raw,dx]=new_laws(p,x,n,r,ff,g,a,phi,dx);
end
cmd=max(p.fuel_min,min([raw p.fuel_max p.capT p.capS]));
dx(1)=max(-p.fuel_rate_lbm_s2,min(p.fuel_rate_lbm_s2,(cmd-f)/p.actualTau));
aw=10*(f+p.actualTau*dx(1)-raw);
if p.mode==2,dx(5:10)=dx(5:10)+phi*aw/(phi'*phi);else,dx(2)=dx(2)+aw;end
b.Derivatives.Data=dx;
end
