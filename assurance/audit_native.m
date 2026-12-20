function audit_native(final,first,second,reference)
% Compare full resolution native runs with repeat and prior controller data.
% Each argument is a run folder or {cases0to4,cases5to8,hot}.
root=fileparts(mfilename('fullpath'));rows=[];
for k=0:9
 x=history(final,k);a=history(first,k);b=history(second,k);r=history(reference,k);
 assert(isequal(a,b) && isequal(x,a),'Native replay mismatch at case %d',k);
 assert(isequal(size(x),size(r)) && all(isfinite(x(:))) && all(isfinite(r(:))));
 diffmax=max(abs(x-r),[],1);
 fprintf('Case %d maximum column deltas %s\n',k,mat2str(diffmax,9));
 assert(diffmax(1)<1e-8);
 if max(diffmax(2:9))>=1e-6,warning('Investigate sample differences in case %d',k);end
 rows(end+1,:)=[k size(x,1) max(abs(x(:)-a(:))) diffmax(4) diffmax(6:8) max(diffmax)];
end
T=array2table(rows,'VariableNames',{'case_id','samples','native_repeat_max','speed_delta_rpm','fuel_delta_kg_s','T4_delta_K','margin_delta_pp','max_numeric_delta_any_column'});
writetable(T,fullfile(root,'native_replay.csv'));disp(T);
score_model(final,first);
disp('NATIVE AUDIT COMPLETE')
end
function z=history(f,k)
if iscell(f),f=f{1+(k>=5)+(k==9)};end
if k==9,name='stress1.mat';else,name=sprintf('six_1_3_%d.mat',k);end
a=load(fullfile(f,name),'trace');z=a.trace;
end
