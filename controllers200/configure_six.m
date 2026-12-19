function p=configure_six(p,G,X,Y,j)
% Designs are frozen before applying any parameter perturbations.
switch p.mode
 case 4
  % Fixed-structure mixed-sensitivity H-infinity design at three speeds.
  persistent library
  if isempty(library),library=cell(1,3);end
  if isempty(library{j}) || ~isequal(library{j}.lin,p.lin)
   target=[8 18 32];w=target(j);K=zeros(3,4);
   for i=1:3
    ab=[1 i-2]*p.lin;
    cost=@(q)score(exp(q),ab,w,logspace(-3,4,450));
    q=fminsearch(cost,log([7e-5 3e-4 1e-6]),optimset('Display','off','MaxIter',300));
    k=exp(q);gamma=score(k,ab,w,logspace(-5,6,30000));
    assert(gamma<100);K(i,:)=[k gamma];
   end
   library{j}=struct('K',K,'lin',p.lin);
  end
  p.H=library{j}.K;
 case 5
  p.band=choose([10 18 26],j);p.obs=choose([12 18 24],j);
  % Local electrical kW equivalent for an acceleration request.
  % g * df/dP is rpm/s per kW including generator losses.
  p.trimSlope=X\G(:,2);
 case 6
  p.band=choose([12 22 32],j);
  p.temp=X\G(:,4);p.surge=X\G(:,6);
  p.dT=max(G(:,5));p.dS=max(G(:,7));
  p.trimMin=min(Y);p.horizon=.12;p.acc=1000;
end
end
function a=choose(v,j)
a=v(j);
end
function gamma=score(k,ab,w,omega)
% SISO stacked [Wp*S; Wu*K*S; Wt*T]. Reject unstable closed loops.
% Include the valve and sensor poles, K=kp+ki/s+kd*s/(1+.01s).
g=ab(1);a=ab(2);
den=conv(conv([1 -a],[.03 1]),[.02 1]);
num=[.01*k(1)+k(3) k(1)+.01*k(2) k(2)];
poles=roots(conv(den,[.01 1 0])+[0 0 0 g*num]);
if max(real(poles))>=0,gamma=1e4+max(real(poles));return,end
s=1i*omega;
K=k(1)+k(2)./s+k(3)*s./(1+.01*s);
L=K.*g./((s-a).*(1+.03*s).*(1+.02*s));
S=1./(1+L);
gamma=max(sqrt(abs((.35+w./s).*S).^2+abs(2200*K.*S).^2+abs((.3+s/65).*L.*S).^2));
end
