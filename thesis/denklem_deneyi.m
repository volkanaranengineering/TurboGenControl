function denklem_deneyi
% Run from a clean R2018b session. Add temporary probes without saving the SLX.
base=fileparts(mfilename('fullpath'));src=fullfile(base,'..','controllers200');
addpath(src);m='TG200_MPC';assert(~bdIsLoaded(m));load_system(m);
cleanup=onCleanup(@()close_system(m,0));
a=load(fullfile(src,'stress_setup.mat'),'EM');p=a.EM;
p.mode=1;p.actualTau=.03;p.h=(1:10)'*.005;p.rho=1e6;
Z=block_params(p,true);assignin(get_param(m,'ModelWorkspace'),'Z',Z);
r=44200;n=43800;
set_param([m '/Reference'],'Value',num2str(r));set_param([m '/Speed'],'Value',num2str(n));
ids=[19 20 23 26 29 36 41 42 49 51 54 77 96 109 110 111 112 113 114 115 116 117 119 120 121 130 131 134 136 146 147 149 155 164 168 191 194 195 197 11 12];
for id=ids
 name=sprintf('N%d',id);h=Simulink.ID.getHandle(sprintf('%s:%d',m,id));
 sys=get_param(h,'Parent');port=[get_param(h,'Name') '/1'];
 add_block('built-in/ToWorkspace',[sys '/' name],'VariableName',name,'SaveFormat','Timeseries','MaxDataPoints','inf');
 add_line(sys,port,[name '/1']);
end
o=sim(m,'ReturnWorkspaceOutputs','on','StopTime','0.0025');
% Independent numerical integration and augmented least squares.
v=(r-Z.n0)/1000;u=(Z.kw(1)-175)/25;z=max(-1,min(1,(n-Z.n0)/1000));
F=[1 u v u*u u*v v*v]*Z.cf(:);lin=[1 z]*Z.lin;g=lin(1);a=lin(2);
t=p.h;E=exp(a*t);D=exp(-t/Z.tau);
L=arrayfun(@(h)integral(@(s)exp(a*(h-s)),0,h),t);
B=arrayfun(@(h)integral(@(s)exp(a*(h-s)-s/Z.tau),0,h),t);
S=g*(L-B);y=-E*(r-n)+g*B*(Z.f0-F);Q=S'*S+Z.rho;
delta=[S;sqrt(Z.rho)]\[-y;0];q=F+delta;
caps=interp1(Z.grid,Z.caps,n);hi=min([caps Z.hi]);cmd=max(Z.lo,min(q,hi));
slope=(cmd-Z.f0)/Z.lag;rate=max(-Z.R,min(Z.R,slope));lost=q-Z.f0-Z.lag*rate;
b=.0002*(r-n);freeze=abs(lost)>1e-10 && sign(lost)==sign(b);bd=b*(~freeze);
expected={n,r-n,v,z,u,F,g,a,t,E,D,L,B,L-B,S,E*(r-n),Z.f0-F,g*B,g*B*(Z.f0-F),y,S'*y,S'*S,Q,-delta,q,caps(1),caps(2),hi,cmd,slope,rate,lost,b,freeze,bd,1,rate,bd,cmd,Z.f0,0};
assert(numel(ids)==numel(expected));rows={};
for j=1:numel(ids)
 name=sprintf('N%d',ids(j));ts=o.get(name);assert(ts.Time(1)==0);
 value=reshape(double(ts.Data),numel(ts.Time),[]);actual=value(1,:)';ref=double(expected{j}(:));
 assert(isequal(size(actual),size(ref)));ratio=abs(actual-ref)./(1e-10+1e-9*abs(ref));
 assert(all(ratio<=1),'Mismatch at %s',name);
 for i=1:numel(ref)
  rows(end+1,:)={name,i,actual(i),ref(i),ratio(i)};
 end
end
T=cell2table(rows,'VariableNames',{'SID','element','simulink','reference','tolerance_ratio'});
writetable(T,fullfile(base,'denklem_deneyi.csv'));
fprintf('CHECKED %d taps, %d values, max ratio %.6g, r %g, n %g, n0 %g, load %g\n',numel(ids),height(T),max(T.tolerance_ratio),r,n,Z.n0,Z.kw(1));
end
