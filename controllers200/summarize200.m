function summarize200(trials)
if nargin==0,trials=1:3;end
names={'MPC','Adaptive','PI_DOB'};
rows=[];best=[];
for m=1:3
 score=inf;
 for j=trials
  load(sprintf('run%d_%d.mat',m,j),'trace','EM','residual');
  z=trace;t=z(:,1);e=z(:,5);f=z(:,6)/.45359237;
  assert(EM.mode==m && max(abs(z(:,4)-z(:,3)-e))<1e-8);
  T=z(:,7);S=z(:,8);r=sqrt(mean(e.^2));[peak,id]=max(abs(e));
  rate=max(abs(diff(f)))/.0025;
  ok=all(T<=EM.limit & S>=EM.floor & f<=min([EM.capT EM.capS EM.fuel_max])+1e-9 & f>=EM.fuel_min) && rate<=EM.fuel_rate_lbm_s2+1e-6;
  a=[m j r mean(abs(e)) mean(e) peak t(id) max(e(t>=220&t<252)) min(e(t>=252)) ...
     max(T) min(S) min(z(:,9)) sum(T>EM.limit) sum(S<EM.floor) ...
     trapz(t,double(f>=min(EM.capT,EM.capS)-1e-8)) rate trapz(t,z(:,6)) residual ok];
  rows=[rows;a];
  if ok && r<score
   score=r;winner=a;w=z;
  end
 end
 assert(isfinite(score));best=[best;winner];
 writetable(array2table(w,'VariableNames',{'mission_s','bus_kW','reference_rpm','rpm','error_rpm','fuel_kg_s','T4_K','margin_pct','sensitivity_pct','bus_V','Nc','PR','Wc_kg_s'}),[names{m} '.csv']);
end
cols={'mode','trial','RMSE_rpm','MAE_rpm','bias_rpm','peak_abs_rpm','peak_time_s','shed_max_rpm','pickup_min_rpm','max_T4_K','min_margin_pct','min_sensitivity_pct','hot_samples','low_margin_samples','cap_s','peak_rate_lbm_s2','fuel_kg','residual','pass'};
writetable(array2table(rows,'VariableNames',cols),'tuning.csv');
writetable(array2table(best,'VariableNames',cols),'best.csv');
disp(best);
end
