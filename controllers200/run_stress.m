function run_stress(modes)
if nargin==0,modes=[1 3 4];end
if any(modes==1) && any(modes~=1)
 run_stress(1);run_stress(modes(modes~=1));return
end
native=isequal(modes,1);
out=fileparts(mfilename('fullpath'));addpath(out);
here=pwd;cl=onCleanup(@()cd(here));cd(fullfile(out,'../TG200'));
TurboGenerator_Dyn_setup_everything();
load(fullfile(out,'stress_setup.mat'));

cache=fullfile(out,sprintf('cache%d',feature('getpid')));
Simulink.fileGenControl('set','CacheFolder',cache,'createDir',true);
m='TG200_Refined';assert(~bdIsLoaded(m));load_system(m);cleanup=onCleanup(@()close_system(m,0));
amb=[m '/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine/Ambient'];
set_param(amb,'T_A_TsVec_M','[536.51 518.67 500.84 483.03 465.22 447.41 429.62 411.84 394.06 389.97 389.97 389.97 389.97 392.25 397.69]+1.8*[0 0 4 8 14 20 0 0 0 0 0 0 0 0 0]');
if native
 install_native(m);
else
set_param([m '/Simple PI controller'],'FunctionName','stress_speed');
add_block('simulink/Sinks/To Workspace',[m '/Caps'],'VariableName','caps','SaveFormat','Timeseries','MaxDataPoints','inf');
add_line(m,'Simple PI controller/2','Caps/1');
end
for mode=modes
  ctl=EM;ctl.mode=mode;ctl.h=(1:10)'*.005;ctl.rho=1e6;
  ctl.decay=exp(-ctl.h/ctl.fuel_tau_s);
  ctl.k=9e-5;ctl.ki=4*ctl.k;ctl.tf=.06;
  if mode==4,ctl=configure_six(ctl,G,X,Y,3);disp(ctl.H);end
  in=Simulink.SimulationInput(m);
  in=in.setVariable('MWS',MWS).setVariable('D',D).setVariable('EM',ctl).setVariable('EP',EP);
  if native,z=block_params(ctl,true);in=in.setVariable('Z',z);end
  in=in.setModelParameter('ReturnWorkspaceOutputs','on','LimitDataPoints','off','StartTime','0','StopTime','15');

  fprintf('Mode %d\n',mode);
  raw=sim(in);if native,assert(all(raw.nativeValid.Data(:)));end
  t=raw.TG_speed.Time(:);N=raw.TG_speed.Data(:);
  assert(numel(t)==6001 && max(abs(t-(0:.0025:15)'))<1e-8);
  ref=interp1(K(:,1),K(:,2),t);err=N-ref;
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
  assert(max(abs(raw.s2.Tt.Data(:)/1.8-273.15-(D.T2_R/1.8-273.15)))<.1);
  diag=reshape(raw.caps.Data,numel(t),4);
  trace=[t x(:,2)/1000 ref N err F*.45359237 T4 sm alt x(:,5) nc pr wc diag];
  assert(all(isfinite(trace(:))));
  fprintf('RMSE %.5f peak %.5f T4 %.3f margin %.3f stress %.3f\n',sqrt(mean(err.^2)),max(abs(err)),max(T4),min(sm),min(alt));
  save(fullfile(out,sprintf('stress%d.mat',mode)),'trace','ctl','residual');
  fprintf('Surge / thermal samples %d %d, rpm extrema %.3f %.3f, final error %.3f\n',sum(diag(:,1)>diag(:,2)&diag(:,2)<diag(:,3)),sum(diag(:,1)>diag(:,3)&diag(:,3)<diag(:,2)),min(N),max(N),err(end));
end
end
