function check_endpoint(native,v2)
% v2 is the revision 2 V6 run directory with source and MAT files.
root=fileparts(fileparts(mfilename('fullpath')));
[~,id]=fileparts(tempname);out=fullfile(root,['cache_' id]);mkdir(out);
for name={'*.m','setup.mat'}
 copyfile(fullfile(v2,name{1}),out);
end
src=fullfile(out,'mpc_sample.m');
s=fileread(src);assert(contains(s,'min(15999,floor(q)+1)'));
fid=fopen(src,'w');fprintf(fid,'%s',strrep(s,'min(15999,floor(q)+1)','min(16000,floor(q)+1)'));fclose(fid);
here=pwd;cleanup=onCleanup(@()cd(here));cd(out);
six_run(1,6,3);
file='six_1_3_6.mat';
x=load(fullfile(native,file));a=load(fullfile(v2,file));b=load(fullfile(out,file));
z=a.ctl.noise;
fprintf('V6 endpoint extrapolated %.10g supplied %.10g rpm\n',2*z(end-1)-z(end-2),z(end));
d=abs(x.trace-a.trace);e=abs(x.trace-b.trace);
assert(isequal(find(any(d>1e-6,2)),16001) && max(e(:))<1e-6);
fprintf('V6 corrected maximum deltas %s\n',mat2str(max(e),9));
T=array2table([a.trace(end,:);b.trace(end,:);x.trace(end,:)],'RowNames',{'legacy','patched_reference','native'},'VariableNames',{'time_s','kW','reference','rpm','error','fuel_kg_s','T4_K','margin','alt','signal5','nc','pr','wc'});
writetable(T,fullfile(root,'assurance','endpoint.csv'),'WriteRowNames',true);
disp('ENDPOINT COMPLETE')
end
