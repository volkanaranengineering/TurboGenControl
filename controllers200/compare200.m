function compare200(modes,trials)
if nargin<1,modes=1:3;end
if nargin<2,trials=1:3;end
if any(modes==1) && any(modes~=1)
 compare200(1,trials);compare200(modes(modes~=1),trials);return
end
native=isequal(modes,1);
out=fileparts(mfilename('fullpath'));addpath(out);
here=pwd;cl=onCleanup(@()cd(here));cd(fullfile(out,'../TG200'));
TurboGenerator_Dyn_setup_everything();
load(fullfile(out,'setup.mat'));
m='TG200_Refined';assert(~bdIsLoaded(m));load_system(m);cleanup=onCleanup(@()close_system(m,0));
amb=[m '/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine/Ambient'];
set_param(amb,'T_A_TsVec_M','[536.51 518.67 500.84 483.03 465.22 447.41 429.62 411.84 394.06 389.97 389.97 389.97 389.97 392.25 397.69]+1.8*[0 0 4 8 14 20 0 0 0 0 0 0 0 0 0]');
if native
 install_native(m);
else
set_param([m '/Simple PI controller'],'FunctionName','speed200');
end
for trial=trials
 for mode=modes
  EM.mode=mode;EM.start=A.speed_cmd_rpm(1);
  horizons=[.14 .08 .05];EM.h=(1:10)'*horizons(trial)/10;
  EM.decay=exp(-EM.h/EM.fuel_tau_s);EM.rho=1e6;
  gains=[5 9 14]*1e-5;EM.k=gains(trial);
  EM.gamma=EM.k*6;EM.ki=EM.k*4;EM.tf=.06;
  in=Simulink.SimulationInput(m);
  in=in.setVariable('MWS',MWS).setVariable('D',D).setVariable('EM',EM).setVariable('EP',EP);
  if native,ctl=EM;ctl.estimate=EM.command;ctl.noisy=false;ctl.actualTau=EM.fuel_tau_s;z=block_params(ctl,false);in=in.setVariable('Z',z);end
  in=in.setModelParameter('ReturnWorkspaceOutputs','on','LimitDataPoints','off','StartTime','0','StopTime','40');
  fprintf('Running %d trial %d\n',mode,trial);
  raw=sim(in);if native,assert(all(raw.nativeValid.Data(:)));end
  t=raw.TG_speed.Time(:);N=raw.TG_speed.Data(:);
  assert(numel(t)==16001 && max(abs(t-(0:.0025:40)'))<1e-8);
  ref=interp1((0:40)',A.speed_cmd_rpm,t);err=N-ref;
  x=reshape(raw.EP_signals.Data,numel(t),[]);
  T4=raw.s4.Tt.Data(:)/1.8;F=raw.TG_fuel.Data(:);
  nc=raw.C_Data.NcMap.Data(:);pr=raw.C_Data.PRMap.Data(:);
  wc=raw.s2.W.Data(:)*.45359237.*sqrt(raw.s2.Tt.Data(:)/518.67)./(raw.s2.Pt.Data(:)/14.695951);
  margin=@(b)100*(interp1(b.speed,b.PR,nc).*wc./pr./interp1(b.speed,b.Wc,nc)-1);
  sm=margin(pk);alt=margin(stress);
  residual=max(abs(raw.TG_errors.Data(:)));
  row=interp1(MWS.HPC.NcVec,MWS.HPC.PRArray,nc);
  tn=raw.T_Data.NcMap.Data(:);tp=raw.T_Data.PRMap.Data(:);
  assert(all(pr>=min(row,[],2)-1e-8 & pr<=max(row,[],2)+1e-8 & tn>=min(MWS.HPT.NcVec)&tn<=max(MWS.HPT.NcVec)&tp>=min(MWS.HPT.PRVec)&tp<=max(MWS.HPT.PRVec)));
  assert(residual<=MWS.Solve.C_Lim && all(all(x(:,[25 26 31])==1)) && max(abs(x(:,2)-interp1(EM.command(:,1),EM.command(:,2),t)))<200);
  assert(max(abs(raw.s2.Tt.Data(:)/1.8-273.15-interp1((0:40)',A.ambient_C,t)))<.1);
  trace=[t+218 x(:,2)/1000 ref N err F*.45359237 T4 sm alt x(:,5) nc pr wc];
  assert(all(isfinite(trace(:))));
  fprintf('RMSE %.5f peak %.5f T4 %.3f margin %.3f stress %.3f\n',sqrt(mean(err.^2)),max(abs(err)),max(T4),min(sm),min(alt));
  save(fullfile(out,sprintf('run%d_%d.mat',mode,trial)),'trace','EM','residual');
 end
end
end
