function capture_model
base=fileparts(mfilename('fullpath'));out=fullfile(base,'model_views');
if ~exist(out,'dir'),mkdir(out);end
here=pwd;back=onCleanup(@()cd(here));
cd(fullfile(base,'..','TG200'));addpath(fullfile(base,'..','controllers200'));
TurboGenerator_Dyn_setup_everything();
m='TG200_Refined';assert(~bdIsLoaded(m));load_system(m);
cl=onCleanup(@()close_system(m,0));
engine=[m '/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine'];
gen=[m '/Averaged generator'];ctrl=[m '/Simple PI controller'];
paths={m,gen,engine,[m '/Outputs']};names={'loop','generator','engine','outputs'};
fid=fopen(fullfile(out,'blocks.tsv'),'w','n','UTF-8');fc=onCleanup(@()fclose(fid));
fprintf(fid,'view\tSID\tblock\ttype\tposition\n');
for i=1:numel(paths)
 sys=paths{i};blocks=find_system(sys,'SearchDepth',1,'LookUnderMasks','all','Type','Block');
 for j=1:numel(blocks)
  b=blocks{j};if strcmp(b,sys),continue,end
  fprintf(fid,'%s\t%s\t%s\t%s\t%s\n',names{i},get_param(b,'SID'),strrep(b,newline,' '),get_param(b,'BlockType'),mat2str(get_param(b,'Position')));
 end
end
set_param(ctrl,'FunctionName','stress_speed','BackgroundColor','yellow');
add_block('simulink/Sinks/To Workspace',[m '/Caps'],'VariableName','caps','SaveFormat','Timeseries','MaxDataPoints','inf','Position',[665 345 750 375],'BackgroundColor','cyan');
add_line(m,'Simple PI controller/2','Caps/1','autorouting','on');
for i=1:numel(paths)
 sys=paths{i};disp(sys);set_param(sys,'ZoomFactor','100');
 print(['-s' sys],'-dpng','-r0',fullfile(out,[names{i} '.png']));
end
disp('CAPTURE COMPLETE')
end
