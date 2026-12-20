function capture_model
base=fileparts(mfilename('fullpath'));out=fullfile(base,'model_views');
if ~exist(out,'dir'),mkdir(out);end
here=pwd;back=onCleanup(@()cd(here));
cd(fullfile(base,'..','TG200'));addpath(fullfile(base,'..','controllers200'));
TurboGenerator_Dyn_setup_everything();
m='TG200_Refined';assert(~bdIsLoaded(m));load_system(m);
cl=onCleanup(@()close_system(m,0));
engine=[m '/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine'];
gen=[m '/Averaged generator'];install_native(m);set_param([m '/MPC'],'BackgroundColor','yellow');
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
for i=1:numel(paths)
 sys=paths{i};disp(sys);set_param(sys,'ZoomFactor','100');
 print(['-s' sys],'-dpng','-r0',fullfile(out,[names{i} '.png']));
end
lib='TG200_MPC';load_system(lib);done=onCleanup(@()close_system(lib,0));
blocks=find_system([lib '/MPC'],'LookUnderMasks','all','Type','Block');
for j=1:numel(blocks)
 b=blocks{j};typ=get_param(b,'BlockType');
 assert(~any(strcmp(typ,{'S-Function','M-S-Function','MATLABFcn','Fcn'})));
 fprintf(fid,'native\tN%s\t%s\t%s\t%s\n',get_param(b,'SID'),b,typ,mat2str(get_param(b,'Position')));
 if strcmp(typ,'SubSystem')
  set_param(b,'ZoomFactor','100');
  print(['-s' b],'-dpng','-r0',fullfile(out,[strrep(get_param(b,'Name'),' ','_') '.png']));
 end
end
fprintf('CAPTURE COMPLETE %d controller blocks including root\n',numel(blocks));
end
