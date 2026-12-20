function out=run_model
root=fileparts(fileparts(mfilename('fullpath')));
[~,id]=fileparts(tempname);out=fullfile(root,['cache_' id]);mkdir(out);
fprintf('New simulation directory %s\n',out);
src=fullfile(root,'controllers200');
for name={'*.m','setup.mat','stress_setup.mat'}
 copyfile(fullfile(src,name{1}),out);
end
here=pwd;cleanup=onCleanup(@()cd(here));cd(out);
six_run(1,0:8,3);
run_stress(1);
fprintf('SIMULATIONS COMPLETE\n');
end
