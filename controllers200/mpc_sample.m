function o=mpc_sample(p,x,n,r,time,hot)
% Continuous fixture adapter. The target-frame supervisor uses mpc_law directly.
if hot
 t=min(15,max(0,time))*400;j=min(6000,floor(t)+1);
 u=(p.estimate(j)+(t-j+1)*(p.estimate(j+1)-p.estimate(j))-175)/25;
else
 t=min(40,max(0,time));j=min(39,floor(t)+1);
 u=(p.estimate(j,2)+(t-j+1)*(p.estimate(j+1,2)-p.estimate(j,2))-190000)/10000;
 if p.noisy
  q=t*400;i=min(15999,floor(q)+1);
  n=n+p.noise(i)+(q-i+1)*(p.noise(i+1)-p.noise(i));
 end
end
if ~isfinite(time),u=NaN;end
o=mpc_law(p,x,n,r,u,hot);
end
