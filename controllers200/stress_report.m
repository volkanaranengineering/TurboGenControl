function stress_report
labels={'MPC','PI_DOB','Hinf'};ids=[1 3 4];rows=[];windows=[];
for i=1:3
 load(sprintf('stress%d.mat',ids(i)),'trace','ctl','residual');
 z=trace;t=z(:,1);e=z(:,5);T=z(:,7);S=z(:,8);u=z(:,14);fs=z(:,15);ft=z(:,16);f=z(:,17);
 assert(all(abs(f-max(ctl.fuel_min,min([u fs ft],[],2)))<1e-9));
 assert(all(z(:,4)>min(ctl.bounds(:,1)) & z(:,4)<max(ctl.bounds(:,1))));
 surge=(u>fs+1e-9 & fs<ft);thermal=(u>ft+1e-9 & ft<fs);
 assert(any(surge) && any(thermal));
 [peak,k]=max(abs(e));hot=T>1350;low=S<15;
 dur=@(a)sum(diff(t).*double(a(1:end-1)));
 rows(i,:)=[sqrt(mean(e.^2)) peak t(k) e(k) min(S) max(T) dur(surge) dur(thermal) ...
  sum(low) dur(low) max(0,15-min(S)) sum(hot) dur(hot) max(0,max(T)-1350) ...
  min(z(:,9)) dur(z(:,9)<15) e(end) residual];
 flags=[surge thermal low hot];
 for j=1:4
  d=diff([0;flags(:,j);0]);on=find(d>0);off=min(numel(t),find(d<0));
  windows=[windows;repmat([ids(i) j],numel(on),1) t(on) t(off)];
 end
 writetable(array2table([z flags],'VariableNames',{'time_s','load_kW','command_rpm','actual_rpm','error_rpm','fuel_kg_s','T4_K','margin_pct','alt_pct','bus_V','Nc','PR','Wc','raw_lbm_s','surge_cap_lbm_s','T4_cap_lbm_s','limited_lbm_s','surge_active','thermal_active','margin_violation','T4_violation'}),['stress_' labels{i} '.csv']);
end
a=array2table(rows,'VariableNames',{'RMSE_rpm','peak_abs_rpm','peak_time_s','signed_at_peak_rpm','min_margin_pct','max_T4_K','surge_active_s','thermal_active_s','margin_bad_samples','margin_bad_s','max_shortfall_pp','T4_bad_samples','T4_bad_s','max_excess_K','min_alt_pct','alt_bad_s','final_error_rpm','max_residual'});
a.controller=labels';writetable(a,'stress_results.csv');
writetable(array2table(windows,'VariableNames',{'mode','event','start_s','end_s'}),'stress_events.csv');disp(a);
end
