function lag_check
% Compare nominal winners to follow-up valve-lag trials, wherever saved.
a=[];
for m=1:6
 for j=1:3
  file=case_file(m,j,3);
  if ~exist(file,'file'),continue,end
  q=load(file);z=q.trace;e=z(:,5);t=z(:,1);
  tail=e(t>=253);dwell=e(t>=230&t<250);
  changes=sum(diff(sign(dwell-mean(dwell)))~=0);
  a=[a;m j sqrt(mean(e.^2)) max(abs(e)) sqrt(mean(dwell.^2)) ...
      changes/40 sqrt(mean(tail.^2)) min(z(:,8)) max(z(:,7))];
 end
end
writetable(array2table(a,'VariableNames',{'mode','trial','RMSE_rpm','peak_rpm','dwell_RMSE_rpm',...
 'dwell_mean_crossing_pairs_per_s','end5_RMSE_rpm','min_margin_pct','max_T4_K'}),'lag_check.csv');
end
