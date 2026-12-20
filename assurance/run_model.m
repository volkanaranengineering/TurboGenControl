function out=run_model(part)
root=fileparts(fileparts(mfilename('fullpath')));
[~,id]=fileparts(tempname);out=fullfile(root,['cache_' id]);mkdir(out);
fprintf('New simulation directory %s\n',out);
src=fullfile(root,'controllers200');
for name={'*.m','TG200_MPC.slx','setup.mat','stress_setup.mat'}
 copyfile(fullfile(src,name{1}),out);
end
here=pwd;cleanup=onCleanup(@()cd(here));cd(out);
if nargin==0,part=0;end
if part==0 || part==1,six_run(1,0:4,3);end
if part==0 || part==2,six_run(1,5:8,3);end
if part==0 || part==3
run_stress(1);
end
fprintf('SIMULATIONS COMPLETE\n');
end
