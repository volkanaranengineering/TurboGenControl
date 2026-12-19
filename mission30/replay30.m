function raw=replay30(k,shortTest)
% R2018b. Run screen30(k) first. Use a fresh session per engine.
if nargin<2,shortTest=false;end
assert(ismember(k,[200 400]));
out=fileparts(mfilename('fullpath'));
here=pwd;restore=onCleanup(@()cd(here));
cd(fullfile(out,'..',sprintf('TG%d',k)));
TurboGenerator_Dyn_setup_everything();
name=fullfile(out,sprintf('TG%d',k));
load([name '_init.mat'],'MWS','EP','EM','D');
m=sprintf('TG%d_Refined',k);
assert(~bdIsLoaded(m),'Use a fresh MATLAB session');
load_system(m);cl=onCleanup(@()close_system(m,0));
amb=[m '/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine/Ambient'];
% Offset the five visited altitude breakpoints, retaining the original table elsewhere.
set_param(amb,'T_A_TsVec_M','[536.51 518.67 500.84 483.03 465.22 447.41 429.62 411.84 394.06 389.97 389.97 389.97 389.97 392.25 397.69]+1.8*[0 0 4 8 14 20 0 0 0 0 0 0 0 0 0]');
MWS.Solve.T=.0025;
in=Simulink.SimulationInput(m);
in=in.setVariable('MWS',MWS).setVariable('D',D).setVariable('EM',EM).setVariable('EP',EP);
in=in.setModelParameter('ReturnWorkspaceOutputs','on','LimitDataPoints','off');
if shortTest
 in=in.setModelParameter('StartTime','29','StopTime','38');
else
 % Keep comparison signals at 400 Hz. Reduce auxiliary workspace logs only.
 keep={'s2','s4','TG_speed','TG_fuel','TG_iter','TG_errors','EP_signals'};
 logs=find_system(m,'LookUnderMasks','all','BlockType','ToWorkspace');
 for j=1:numel(logs)
   if ~ismember(get_param(logs{j},'VariableName'),keep)
     set_param(logs{j},'Decimation','400');
   end
 end
 fprintf('%s TG%d starting full replay, Vref %.3f V\n',datestr(now,31),k,EP.Vref);
end
raw=sim(in);
t=raw.TG_speed.Time(:);N=raw.TG_speed.Data(:);
x=reshape(raw.EP_signals.Data,numel(t),[]);
A=readtable([name '_mission.csv']);
ref=interp1(A.time_s,[A.demand_kW A.speed_cmd_rpm A.ambient_C A.pressure_kPa],t);
err=abs([x(:,4)/1000-ref(:,1) N./ref(:,2)-1 x(:,5)/EP.Vref-1 raw.s2.Tt.Data(:)/1.8-273.15-ref(:,3) raw.s2.Pt.Data(:)*6.894757293-ref(:,4)]);
if ~shortTest
 % Preserve all solver samples even when a subsequent acceptance check fails.
 fuel_kg_s=raw.TG_fuel.Data(:)*.45359237;
 T4_K=raw.s4.Tt.Data(:)/1.8;
 bus_V=x(:,5); Vref=EP.Vref; load_kW=x(:,2)/1000;
 flow=max(abs(reshape(raw.TG_errors.Data,numel(t),[])),[],2);
 iterations=raw.TG_iter.Data(:);
 flags=x(:,[25 26 27 31]);
 save([name '_dynamic.mat'],'t','N','fuel_kg_s','T4_K','bus_V','Vref','load_kW','err','flow','iterations','flags');
 fprintf('Saved %d samples. Max flow residual %g / %g, iterations %g / %g\n',...
   numel(t),max(flow),MWS.Solve.C_Lim,max(iterations),MWS.Solve.Max_Iter);
end
fprintf('TG%d %.3f to %.3f s, max demand error kW, speed and bus fractional errors, inlet errors C and kPa\n',k,t(1),t(end));disp(max(err));
assert(all(max(err)<[.001 .05 .05 .1 .05]) && max(abs(x(:,2)/1000-ref(:,1)))<.001*k);
assert(max(raw.s4.Tt.Data(:))/1.8<1350 && max(abs(raw.TG_errors.Data(:)))<=MWS.Solve.C_Lim);
assert(all(all(x(:,25:26)==1)) && all(x(:,31)==1));
if shortTest
 assert(t(1)==29 && t(end)==38);
else
 assert(t(1)==0 && t(end)==1800);
end
disp('Replay checks passed');
end

