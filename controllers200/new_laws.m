function [raw,dx]=new_laws(p,x,n,r,ff,g,a,phi,dx)
e=r-n;f=x(1);I=x(2);
switch p.mode
 case 4
  % Interpolate neighboring robust designs on measured shaft speed.
  v=max(-1,min(1,(n-p.n0)/125));j=1+(v>0);b=v+2-j;
  K=p.H(j,:)*(1-b)+p.H(j+1,:)*b;
  dx(3)=(n-x(3))/.01;
  raw=ff+K(1)*e+I-K(3)*dx(3);dx(2)=K(2)*e;
 case 5
  % Extended state observer in rpm and rpm/s. The lumped disturbance
  % includes errors in the electrical load and gas-path torque estimates.
  w=p.obs;innov=n-x(3);gain=phi'*p.trimSlope;
  dx(3)=-a*e+gain*(f-ff)+x(4)+2*w*innov;
  dx(4)=w*w*innov;
  % Invert the local shaft balance and evaluate nonlinear inverse fuel
  % map at the equivalent electrical power, with fixed commanded speed.
  slope=p.cf(2)+2*p.cf(4)*phi(2)+p.cf(5)*phi(3);
  du=((p.band+a)*e-x(4))/(gain*slope);
  du=min(5,max(-5,du));
  raw=ff+slope*du+p.cf(4)*du*du+I;
  dx(2)=2*p.band*e/gain;
 case 6
  % Predicted T4 and margin at current demand define local fuel bounds.
  T=phi'*p.temp;sm=phi'*p.surge;
  upper=min([p.capT p.capS p.fuel_max ff+(p.limit-10-T)/p.dT ...
      ff+(sm-p.floor-2)/p.dS ff+(p.acc+a*e)/g]);
  lower=max(p.fuel_min,ff+(-p.acc+a*e)/g);
  kp=p.band/g;ki=4*kp;
  % Freeze measured speed for a short-horizon PI and valve prediction.
  % Select the largest feasible fraction of the reference increment.
  h=p.horizon;tau=p.fuel_tau_s;d=exp(-h/tau);
  free=d*f+(1-d)*(ff+I);
  move=((1-d)*kp+(h-tau*(1-d))*ki)*e;
  alpha=1;
  if move>0,alpha=(upper-free)/move;elseif move<0,alpha=(lower-free)/move;end
  eg=min(1,max(0,alpha))*e;
  demand=ff+kp*eg+I;
  raw=min(upper,max(lower,demand));
  dx(2)=ki*eg+10*(raw-demand);
end
end
