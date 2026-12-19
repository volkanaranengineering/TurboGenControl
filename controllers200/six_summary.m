function chosen=six_summary(tuningOnly)
% Run from controllers200. Saved native replays are also the verification data.
if nargin<1,tuningOnly=false;end
names={'MPC','Adaptive','PI_DOB','Hinf','NDI_ESO','PI_RG'};
scenarios={'nominal','inertia_80','inertia_120','valve_60ms','LHV_95','LHV_105','noise_2rpm','estimate_95','estimate_105'};
cols={'mode','trial','case_id','RMSE_rpm','peak_rpm','peak_time_s','bias_rpm','max_T4_K','min_margin_pct','min_alt_pct','max_alt_pct','T4_violations','margin_violations','alt_violations','cap_samples','peak_slew','fuel_kg','residual','pass','late_RMSE_rpm'};
tune=[];allrows=[];chosen=zeros(1,6);H=[];
for m=1:6
 best=inf;
 for j=1:3
  if m<4
   q=load(sprintf('run%d_%d.mat',m,j));q.ctl=q.EM;
  else
   q=load(case_file(m,j,0));
  end
  a=metrics(q,m,j,0);tune=[tune;a];
  if m==4,H=[H;repmat(j,3,1) q.ctl.n0+[-125;0;125] q.ctl.H];end
  if a(19) && a(4)<best
   chosen(m)=j;winner=a;best=a(4);tr=q.trace;
  end
 end
 assert(chosen(m)>0);allrows=[allrows;winner];
 if m>=4
  writetable(array2table(tr,'VariableNames',{'mission_s','bus_kW','reference_rpm','rpm','error_rpm','fuel_kg_s','T4_K','margin_pct','sensitivity_pct','bus_V','Nc','PR','Wc_kg_s'}),[names{m} '.csv']);
 end
end
disp(chosen);
writetable(array2table(H,'VariableNames',{'trial','rpm','Kp','Ki','Kd','grid_gamma'}),'hinf_gains.csv');
writeRows(tune,'six_tuning.csv',cols,names,scenarios);
if tuningOnly,return,end
for sc=1:8
 for m=1:6
  j=chosen(m);q=load(case_file(m,j,sc));
  assert(q.sc==sc && q.trial==j && q.mode==m);
  if sc==6
   assert(abs(sqrt(mean(q.ctl.noise.^2))-2)<1e-9);
   if m==1,noise=q.ctl.noise;else,assert(isequal(q.ctl.noise,noise));end
  end
  allrows=[allrows;metrics(q,m,j,sc)];
 end
end
writeRows(allrows,'six_cases.csv',cols,names,scenarios);
end
function writeRows(a,file,cols,names,scenarios)
b=array2table(a,'VariableNames',cols);
b.controller=reshape(names(b.mode),[],1);b.scenario=reshape(scenarios(1+b.case_id),[],1);
writetable(b,file);
end
function a=metrics(q,m,j,sc)
z=q.trace;p=q.ctl;t=z(:,1);e=z(:,5);f=z(:,6)/.45359237;
assert(p.mode==m && all(isfinite(z(:))) && max(abs(t-(218:.0025:258)'))<1e-8 && max(abs(z(:,4)-z(:,3)-e))<1e-8);
[peak,i]=max(abs(e));T=z(:,7);S=z(:,8);alt=z(:,9);
rate=max(abs(diff(f)))/.0025;cap=min([p.capT p.capS p.fuel_max]);
ok=all(T<=p.limit & S>=p.floor & f<=cap+1e-9 & f>=p.fuel_min) && rate<=p.fuel_rate_lbm_s2+1e-6;
a=[m j sc sqrt(mean(e.^2)) peak t(i) mean(e) max(T) min(S) min(alt) max(alt) sum(T>p.limit) sum(S<p.floor) sum(alt<p.floor) sum(f>=cap-1e-8) rate trapz(t,z(:,6)) q.residual ok sqrt(mean(e(t>=220).^2))];
end
