function compare30(engines)
% Compare complete native 400 Hz traces with the original 1 Hz estimates.
if nargin==0,engines=[200 400];end
root=fileparts(mfilename('fullpath'));
summary=table();phases=table();
edges=[0 180 660 1140 1500 1590 1800];
for k=engines
 name=fullfile(root,sprintf('TG%d',k));
 m=readtable([name '_mission.csv']);s=readtable([name '_steady.csv']);
 b=load([name '_init.mat'],'MWS','EP');
 r=load([name '_dynamic.mat']);t=r.t;
 assert(isequal(size(t),[720001 1]) && max(abs(t-(0:720000)'/400))<1e-9);
 assert(isequal(m.time_s,(0:1800)') && isequal(m.time_s,s.time_s) && all(s.valid==1));
 assert(b.EP.Vref==r.Vref);
 ref=interp1(m.time_s,[s.fuel_kg_h s.T4_K m.speed_cmd_rpm m.demand_kW],t);
 ref=[ref(:,1:3) r.Vref*ones(size(t)) ref(:,4)];
 dyn=[r.fuel_kg_s*3600 r.T4_K r.N r.bus_V r.load_kW];
 assert(all(all(isfinite([ref dyn r.flow r.iterations r.err r.flags]))));
 assert(all(r.fuel_kg_s>0));
 delta=dyn-ref;
 mass=cumtrapz(t,[ref(:,1) dyn(:,1)])/3600;
 energy=trapz(t,[ref(:,5) dyn(:,5)])/3600;
 assert(abs(mass(end,1)-trapz(s.time_s,s.fuel_kg_h)/3600)<1e-8);
 assert(max(abs(r.err(:,2)-abs(delta(:,3)./ref(:,3))))<1e-10);
 ix=1:400:numel(t);
 sampled=array2table([t(ix) mass(ix,:) ref(ix,1) dyn(ix,1) ref(ix,2) dyn(ix,2) ref(ix,3) dyn(ix,3) ref(ix,4) dyn(ix,4) ref(ix,5) dyn(ix,5)],...
 'VariableNames',{'time_s','steady_kg','dynamic_kg','steady_kg_h','dynamic_kg_h','steady_T4_K','dynamic_T4_K','command_rpm','dynamic_rpm','ref_V','dynamic_V','command_kW','dynamic_kW'});
 writetable(sampled,[name '_comparison.csv']);
 % Preserve excursions between the whole-second samples for plotting.
 bands=zeros(1800,8);
 for col=1:4
   block=reshape(delta(1:end-1,col),400,[]);
   bands(:,2*col-1:2*col)=[min(block)' max(block)'];
 end
 writetable(array2table([t(ix(1:end-1)) bands],'VariableNames',...
 {'start_s','low_kg_h','high_kg_h','low_K','high_K','low_rpm','high_rpm','low_V','high_V'}),[name '_bands.csv']);
 metrics={'fuel_kg_h';'T4_K';'speed_rpm';'bus_V';'DC_kW'};
 [lo,il]=min(dyn);[hi,ih]=max(dyn);
 [peak,ip]=max(abs(delta));
 idx=sub2ind(size(dyn),ip,1:5);
 avg=@(a)trapz(t,a)'/1800;
 z=table(repmat(k,5,1),metrics,avg(ref),avg(dyn),min(ref)',max(ref)',lo',t(il),hi',t(ih),...
   avg(delta),avg(abs(delta)),sqrt(avg(delta.^2)),peak',delta(idx)',t(ip),ref(idx)',dyn(idx)',100*max(abs(delta./ref))',...
   'VariableNames',{'TG','signal','steady_mean','dynamic_mean','steady_min','steady_max','dynamic_min','min_s','dynamic_max','max_s',...
   'bias','MAE','RMSE','max_abs_error','signed_error_at_worst','worst_s','ref_at_worst','actual_at_worst','max_abs_pct'});
 summary=[summary;z];
 for j=0:6
   if j==0,a=0;u=1800;else,a=edges(j);u=edges(j+1);end
   ii=(1+400*a):(1+400*u);
   kg=mass(ii(end),:)-mass(ii(1),:);
   row=[k a u kg diff(kg) 100*diff(kg)/kg(1) trapz(t(ii),[ref(ii,5) dyn(ii,5)])/3600 ...
       max(ref(ii,2)) max(dyn(ii,2)) max(abs(delta(ii,2:4))) 100*max(r.err(ii,2:3))];
   phases=[phases;array2table(row,'VariableNames',{'TG','start_s','end_s','steady_kg','dynamic_kg','delta_kg','delta_pct',...
    'request_kWh','delivered_kWh','steady_peak_K','dynamic_peak_K','max_abs_K','max_abs_rpm','max_abs_V','max_speed_pct','max_bus_pct'})];
 end
 lim=b.MWS.Solve;
 fprintf('TG%d: %d points, %.9f vs %.9f kg, delivered %.8f of %.8f kWh\n',k,numel(t),mass(end,2),mass(end,1),energy(2),energy(1));
 fprintf('Residual %.5g / %.5g, iterations %d / %d, limited samples %d, max inlet deviations %.6g C %.6g kPa\n',...
 max(r.flow),lim.C_Lim,max(r.iterations),lim.Max_Iter,nnz(r.flags(:,3)),max(r.err(:,4)),max(r.err(:,5)));
 assert(all(max(r.err)<[.001 .05 .05 .1 .05]) && max(abs(delta(:,5)))<.001*k);
 assert(max(r.T4_K)<1350 && max(r.flow)<=lim.C_Lim && max(r.iterations)<lim.Max_Iter);
 assert(all(all(r.flags(:,[1 2 4])==1)));
end
if ~isequal(engines,[200 400]),disp(summary);disp(phases);return;end
writetable(summary,fullfile(root,'comparison.csv'));
writetable(phases,fullfile(root,'phases.csv'));
disp('Both comparisons verified');
end
