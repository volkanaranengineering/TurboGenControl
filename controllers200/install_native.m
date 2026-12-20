function install_native(m)
% Substitute only the controller in the in-memory TG200 plant.
lib='TG200_MPC';own=~bdIsLoaded(lib);load_system(lib);
if own,cl=onCleanup(@()close_system(lib,0));end
old='Simple PI controller';pos=get_param([m '/' old],'Position');
delete_line(m,'Model Source1/1',[old '/1']);
delete_line(m,'1st order  Sensor/1',[old '/2']);
delete_line(m,[old '/1'],'Fuel limits/1');
delete_line(m,[old '/1'],'TG_PI/1');
delete_block([m '/' old]);
add_block([lib '/MPC'],[m '/MPC'],'Position',pos);
add_line(m,'Model Source1/1','MPC/1','autorouting','on');
add_line(m,'1st order  Sensor/1','MPC/2','autorouting','on');
add_line(m,'MPC/1','Fuel limits/1','autorouting','on');
add_line(m,'MPC/1','TG_PI/1','autorouting','on');
for j=1:2
 names={'Caps','Valid MPC'};vars={'caps','nativeValid'};
 add_block('built-in/ToWorkspace',[m '/' names{j}],'VariableName',vars{j},'SaveFormat','Timeseries','MaxDataPoints','inf','Position',[460+115*(j-1) 465 555+115*(j-1) 500]);
 add_line(m,['MPC/' num2str(j+1)],[names{j} '/1'],'autorouting','on');
end
end
