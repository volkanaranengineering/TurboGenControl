function stress_speed(b)
b.NumDialogPrms=1;b.NumInputPorts=2;b.NumOutputPorts=2;
b.SetPreCompInpPortInfoToDynamic;b.SetPreCompOutPortInfoToDynamic;
for k=1:2,b.InputPort(k).SamplingMode='Sample';b.OutputPort(k).SamplingMode='Sample';b.InputPort(k).Dimensions=1;b.InputPort(k).DirectFeedthrough=true;end
b.OutputPort(1).Dimensions=1;b.OutputPort(2).Dimensions=4;b.NumContStates=10;b.SampleTimes=[0 0];b.SimStateCompliance='DefaultSimState';
b.RegBlockMethod('InitializeConditions',@init);b.RegBlockMethod('Outputs',@out);b.RegBlockMethod('Derivatives',@deriv);
end
function init(b)
p=b.DialogPrm(1).Data;b.ContStates.Data=[p.fuel_initial;0;p.start;0;zeros(6,1)];
end
function out(b)
b.OutputPort(1).Data=b.ContStates.Data(1);
[~,diag]=law(b);b.OutputPort(2).Data=diag;
end
function deriv(b)
b.Derivatives.Data=law(b);
end
function [dx,diag]=law(b)
p=b.DialogPrm(1).Data;x=b.ContStates.Data;
r=b.InputPort(1).Data;n=b.InputPort(2).Data;e=r-n;
% Same current power request as the generator. No future power samples used.
q=min(numel(p.estimate)-1,max(0,b.CurrentTime*400));j=min(numel(p.estimate)-1,floor(q)+1);
u=(p.estimate(j)+(q-j+1)*(p.estimate(j+1)-p.estimate(j))-175)/25;
v=(r-p.n0)/1000;phi=[1;u;v;u*u;u*v;v*v];
ff=p.cf'*phi;f=x(1);tau=p.fuel_tau_s;
ab=[1 min(1,max(-1,(n-p.n0)/1000))]*p.lin;
g=ab(1);a=ab(2);dx=zeros(10,1);
switch p.mode
 case 1
  % Frozen linear model, 10 predictions, one held input. Exact valve lag.
  h=p.h;if abs(a)<1e-9,L=h;else,L=expm1(a*h)/a;end
  B=(exp(a*h)-p.decay)/(a+1/tau);
  S=g*(L-B);bias=x(2);
  free=-exp(a*h)*e+g*B*(f-ff-bias);
  % Scalar convex QP regularized toward trim+bias, projected below.
  raw=ff+bias-(S'*free)/(S'*S+p.rho);
  dx(2)=.00020*e;
 case 3
  % Filtered inverse shaft dynamics: estimate additive fuel disturbance.
  dx(3)=(n-x(3))/p.tf;dx(4)=(f-ff-x(4))/p.tf;
  d=(dx(3)+a*e)/g-x(4);
  raw=ff+p.k*e+x(2)-d;
  dx(2)=p.ki*e;
 case 4
  v=max(-1,min(1,(n-p.n0)/1000));j=1+(v>0);b2=v+2-j;
  K=p.H(j,:)*(1-b2)+p.H(j+1,:)*b2;
  dx(3)=(n-x(3))/.01;
  raw=ff+K(1)*e+x(2)-K(3)*dx(3);dx(2)=K(2)*e;
end
q=min(size(p.bounds,1)-1,max(0,(n-p.bounds(1,1))/90));
j=min(size(p.bounds,1)-1,floor(q)+1);
caps=p.bounds(j,2:3)+(q-j+1)*(p.bounds(j+1,2:3)-p.bounds(j,2:3));
cmd=max(p.fuel_min,min([raw p.fuel_max caps]));
diag=[raw;caps';cmd];
dx(1)=max(-p.fuel_rate_lbm_s2,min(p.fuel_rate_lbm_s2,(cmd-f)/p.actualTau));
% Common conditional integration: freeze only when correction would
% push farther into an amplitude or valve rate constraint.
lost=raw-f-p.actualTau*dx(1);
if abs(lost)>1e-10 && lost*dx(2)>0,dx(2)=0;end
end
