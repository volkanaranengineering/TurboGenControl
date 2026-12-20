function native_boundaries
% Copy subsystems by block path without substituting their internals.
base=fileparts(mfilename('fullpath'));src=fullfile(base,'..','controllers200');addpath(src);
lib='TG200_MPC';assert(~bdIsLoaded(lib));load_system(lib);cl=onCleanup(@()close_system(lib,0));
rows={};
for hot=0:1
 if hot,file='stress_setup.mat';tag='H';else,file='setup.mat';tag='C';end
 a=load(fullfile(src,file),'EM');p=a.EM;p.actualTau=.03;p.mode=1;p.h=(1:10)'*.005;p.rho=1e6;
 if ~hot,p.noisy=false;p.estimate=p.command;end
 Z=block_params(p,hot);
 % Include both endpoints, every midpoint and requests at or around each bound.
 n=(42660:45:45540)';caps=interp1(Z.grid,Z.caps,n);
 upper=min([Z.hi+0*n caps],[],2);
 raw=[Z.lo+0*n-1e-6 Z.lo+0*n Z.lo+0*n+1e-6 upper-1e-6 upper upper+1e-6 Z.hi+1e-6+0*n];
 desired=max(Z.lo,min(raw,repmat(upper,1,size(raw,2))));
 data=[raw(:) repmat(n,7,1)];
 y=exercise('Protection',Z,data,3);
 compare('Projection',y,[desired(:) repmat(caps,7,1)]);
 % Both profile rules including strict deadband and all directions.
 [e,loss]=ndgrid([-100 0 100],[-.01 -1.01e-10 -1e-10 0 1e-10 1.01e-10 .01]);
 w=.0002*e(:);l=loss(:);want=w-10*l;
 if hot,want=w;want(abs(l)>1e-10 & l.*w>0)=0;end
 compare('Windup',exercise('Bias',Z,[e(:) l],1),want);
 for tau=[.03 .06]
  z=Z;z.lag=tau;f=.035*ones(7,1);k=[-2 -1 -.5 0 .5 1 2]';
  c=f+tau*z.R*k;rate=max(-z.R,min(z.R,k*z.R));request=c+.001;
  compare(sprintf('Valve %g',tau),exercise('Valve',z,[c f request],3),[rate request-f-tau*rate k*z.R]);
 end
 % Test coefficients just inside, on and outside the polynomial handover.
 offsets=[-.00101 -.001 -.00099 -1e-12 0 1e-12 .00099 .001 .00101]';
 drift=[offsets;offsets-1/Z.tau];L=zeros(numel(drift),10);B=L;
 for i=1:numel(drift)
  for j=1:10
   h=Z.h(j);r=drift(i);
   L(i,j)=integral(@(t)exp(r*(h-t)),0,h);
   B(i,j)=integral(@(t)exp(r*(h-t)-t/Z.tau),0,h);
  end
 end
 compare('Horizon',exercise('Horizon',Z,drift,3),[exp(drift*Z.h') L B]);
 % Sweep the complete load fixture, including interpolation midpoints.
 if hot,N=12001;step=.00125;else,N=81;step=.5;end
 time=(0:N-1)'*step;ref=Z.n0+Z.d*sin(time);speed=Z.n0+1.25*Z.d*cos(time);
 u=(interp1(Z.t,Z.kw,time)-Z.center)/Z.scale;v=(ref-Z.n0)/Z.d;
 fit=[ones(N,1) u v u.^2 u.*v v.^2]*Z.cf;
 gains=[ones(N,1) min(1,max(-1,(speed-Z.n0)/Z.d))]*Z.lin;
 compare('Schedule',exercise('Schedule',Z,[ref speed],5,step),[ref-speed gains fit speed]);
 if ~hot
  % Last segment must consume the final sample even at minor solver steps.
  Z.nt=(0:16000)'/400;Z.noise=zeros(16001,1);Z.noise(end-2:end)=[2;-1;4];
  t=(0:32000)'/800;input=Z.n0+zeros(size(t));
  output=exercise('Schedule',Z,[input input],5,.00125);
  compare('Noise',output(:,5),input+interp1(Z.nt,Z.noise,t));
 end
end
T=cell2table(rows,'VariableNames',{'profile','test','samples','values','max_abs_error','tolerance_ratio','passed'});
writetable(T,fullfile(base,'native_boundaries.csv'));disp(T);assert(all(T.passed));disp('BOUNDARIES COMPLETE')
 function compare(label,actual,expected)
  assert(isequal(size(actual),size(expected)));
  err=abs(actual(:)-expected(:));ratio=max(err./(1e-10+1e-9*abs(expected(:))));
  rows(end+1,:)={tag,label,size(actual,1),numel(actual),max(err),ratio,double(all(isfinite(actual(:))) && ratio<=1)};
 end
end
function y=exercise(name,Z,x,count,step)
if nargin<5,step=.0025;end
m='TG200_BlockVectors';assert(~bdIsLoaded(m));new_system(m);cleanup=onCleanup(@()close_system(m,0));
t=(0:size(x,1)-1)'*step;
set_param(m,'SolverType','Fixed-step','Solver','ode4','FixedStep',num2str(step,17),'StopTime',num2str(t(end),17));
w=get_param(m,'ModelWorkspace');assignin(w,'Z',Z);
add_block(['TG200_MPC/MPC/' name],[m '/Unit']);
for i=1:size(x,2)
 key=sprintf('input%d',i);assignin(w,key,[t x(:,i)]);
 add_block('built-in/FromWorkspace',[m '/' key],'VariableName',key,'Interpolate','on');
 add_line(m,[key '/1'],sprintf('Unit/%d',i));
end
for i=1:count
 key=sprintf('output%d',i);
 add_block('built-in/ToWorkspace',[m '/' key],'VariableName',key,'SaveFormat','Timeseries','MaxDataPoints','inf');
 add_line(m,sprintf('Unit/%d',i),[key '/1']);
end
o=sim(m,'ReturnWorkspaceOutputs','on');y=[];
for i=1:count
 log=o.get(sprintf('output%d',i));assert(numel(log.Time)==numel(t) && max(abs(log.Time(:)-t))<1e-9);
 y=[y reshape(log.Data,numel(t),[])];
end
end
