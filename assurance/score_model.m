function score_model(folder,repeat)
here=fileparts(mfilename('fullpath'));
src=fullfile(here,'..','controllers200');
rows=[];load(fullfile(src,'setup.mat'),'pk','stress');
for k=0:9
 hot=k==9;
 if hot,name='stress1.mat';else,name=sprintf('six_1_3_%d.mat',k);end
 a=folder;b=repeat;
 part=1+(k>=5)+hot;
 if iscell(folder),a=folder{part};end
 if iscell(repeat),b=repeat{part};end
 d=load(fullfile(a,name));other=load(fullfile(b,name));assert(isequal(d.trace,other.trace));z=d.trace;p=d.ctl;
 t=z(:,1)-218*(~hot);e=z(:,4)-z(:,3);f=z(:,6)/.45359237;
 assert(all(isfinite(z(:))) && max(abs(e-z(:,5)))<1e-8 && d.residual<=1e-9);
 assert(max(abs(t-(0:.0025:(40-25*hot))'))<1e-8)
 sm=@(a)100*(interp1(a.speed,a.PR,z(:,11)).*z(:,13)./z(:,12)./interp1(a.speed,a.Wc,z(:,11))-1);
 assert(max(abs(sm(pk)-z(:,8)))<1e-7 && max(abs(sm(stress)-z(:,9)))<1e-7)
 loaderr=max(abs(z(:,2)*1000-interp1(p.command(:,1),p.command(:,2),t)));
 slew=max(abs(diff(f)))/.0025;
 fs=0;ft=0;sel=0;
 if hot
  s=z(:,14)>z(:,15)+1e-9 & z(:,15)<z(:,16);
  thermal=z(:,14)>z(:,16)+1e-9 & z(:,16)<z(:,15);
  fs=sum(s(1:end-1))*.0025;ft=sum(thermal(1:end-1))*.0025;
  assert(~s(end)&&~thermal(end))
  sel=max(abs(z(:,17)-max(p.fuel_min,min([z(:,14:16) p.fuel_max+0*t],[],2))));
  writetable(array2table([z s thermal z(:,8)<15 z(:,7)>1350],'VariableNames', ...
   {'time','load','ref','rpm','err','kg_s','T4','margin','alternate','bus','Nc','PR','Wc','raw','surge','thermal','cmd','sflag','tflag','low','high'}),fullfile(a,'hot.csv'));
 end
 [peak,i]=max(abs(e));
 rows(end+1,:)=[k numel(t) e(1) abs(f(1)-p.fuel_initial) sqrt(mean(e.^2)) peak t(i) e(end) sqrt(mean(e(t>=2).^2)) min(z(:,8)) max(z(:,7)) sum(z(:,8)<15) sum(z(:,7)>1350) min(z(:,9)) sum(z(1:end-1,9)<15)*.0025 min(f) max(f) slew loaderr fs ft sel d.residual p.fuel_min p.fuel_max p.fuel_rate_lbm_s2 max(abs(d.trace(:)-other.trace(:)))];
end
writetable(array2table(rows,'VariableNames',{'case_id','samples','initial_rpm_error','initial_fuel_delta','rmse','peak','peak_s','final_rpm_error','late_rmse','SMmin','T4max','low_count','hot_count','alternate_min','alternate_low_s','min_f','max_f','slew','load_error_W','surge_s','thermal_s','selector_delta','residual','floor_f','ceiling_f','rate_limit','repeat_delta'}),fullfile(here,'model.csv'));
disp('SCORE COMPLETE')
end
