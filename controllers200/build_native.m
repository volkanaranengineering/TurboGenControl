function build_native
% Rebuild the portable two-input controller and its standalone trim fixture.
root=fileparts(mfilename('fullpath'));addpath(root);
m='TG200_MPC';assert(~bdIsLoaded(m));new_system(m);
cleanup=onCleanup(@()close_system(m,0));
set_param(m,'Solver','ode4','SolverType','Fixed-step','FixedStep','0.0025','StopTime','1');
p=m;top=[m '/MPC'];sub('MPC',240,90,220,160);
p=top;
input('Reference',1,70);input('Speed',2,210);
sub('Schedule',135,45,155,200);
sub('Horizon',400,65,145,140);
sub('Optimizer',665,40,165,260);
sub('Protection',945,55,165,210);
sub('Valve',1220,50,155,210);
sub('Bias',960,425,150,170);
sub('Validity',650,410,170,285);
node('Integrator','Metered',1510,105,{},'InitialCondition','Z.f0');
node('Integrator','Integral',1210,490,{},'InitialCondition','0');
out('Fuel',1,1690,120,'Metered');

p=[top '/Schedule'];
input('Demand',1,65);input('Measured',2,195);
node('Clock','Time',32,365,{});
lookup('Noise',185,250,'Time','Z.nt','Z.noise');
lookup('Load',185,400,'Time','Z.t','Z.kw');
sum2('Sensed',340,195,'Measured','Noise','++');
sum2('Error',515,55,'Demand','Sensed','+-');
con('Center',205,135,'Z.n0');
sum2('Ref delta',340,70,'Demand','Center','+-');
gain('V',510,135,'Ref delta','1/Z.d');
sum2('Speed delta',520,225,'Sensed','Center','+-');
gain('Normalize',670,235,'Speed delta','1/Z.d');
node('Saturate','Schedule z',820,240,{'Normalize'},'LowerLimit','-1','UpperLimit','1');
con('Midpoint',185,500,'Z.center');
sum2('Load delta',340,410,'Load','Midpoint','+-');
gain('U',505,420,'Load delta','1/Z.scale');
prod2('U squared',685,445,'U','U');
prod2('Cross term',685,535,'U','V');
prod2('V squared',685,625,'V','V');
con('Unity',720,340,'1');
mux('Basis',880,395,{'Unity','U','V','U squared','Cross term','V squared'});
con('Fit',995,585,'Z.cf');
node('DotProduct','Trim',1130,450,{'Fit','Basis'});
gain('Fuel slope',1000,165,'Schedule z','Z.lin(2,1)');
gain('Speed slope',1000,260,'Schedule z','Z.lin(2,2)');
con('G intercept',1010,72,'Z.lin(1,1)');
con('A intercept',1010,350,'Z.lin(1,2)');
sum2('Gain g',1180,160,'G intercept','Fuel slope','++');
sum2('Drift a',1180,265,'A intercept','Speed slope','++');
out('e',1,1390,42,'Error');out('g',2,1390,165,'Gain g');out('a',3,1390,265,'Drift a');
out('F',4,1390,465,'Trim');out('n',5,1390,655,'Sensed');
p=[top '/Horizon'];input('Drift',1,80);
con('Times',160,210,'Z.h');
prod2('Exponent',305,80,'Drift','Times');
node('Math','E',445,80,{'Exponent'},'Operator','exp');
con('Inverse tau',145,365,'1/Z.tau');sum2('Shift',305,325,'Drift','Inverse tau','++');
con('Decay',460,460,'exp(-Z.h/Z.tau)');
con('Ones',465,195,'ones(10,1)');
sum2('Delta E',625,135,'E','Ones','+-');sum2('Delta valve',625,335,'E','Decay','+-');
sub('Kernel L',820,125,150,130);sub('Kernel B',820,340,150,130);
for k=1:2
 hsys=p;if k==1,whichK='Kernel L';else,whichK='Kernel B';end
 p=[hsys '/' whichK];input('Rate',1,60);input('Numerator',2,210);
 node('Abs','Magnitude',170,45,{'Rate'});
 con('Threshold',170,130,'1e-3');rel('Near zero',330,60,'Magnitude','Threshold','<');
 con('Safe one',335,160,'1');choose('Divisor',490,150,'Safe one','Near zero','Rate');
 div2('Regular',660,215,'Numerator','Divisor');
 con('Time vector',130,350,'Z.h');prod2('Argument',290,350,'Time vector','Rate');
 gain('Half',450,325,'Argument','0.5');prod2('Square',450,440,'Argument','Argument');
 gain('Sixth',605,440,'Square','1/6');con('Unit',605,550,'ones(10,1)');
 node('Sum','Series',740,365,{'Unit','Half','Sixth'},'Inputs','+++','IconShape','rectangular');
 if k==1,scale='Z.h';else,scale='Z.h.*exp(-Z.h/Z.tau)';end
 con('Limit',765,505,scale);prod2('Local',910,390,'Series','Limit');
 choose('Select',1070,215,'Local','Near zero','Regular');out('Integral',1,1230,230,'Select');
 p=hsys;
end
wire('Drift','Kernel L',1);wire('Delta E','Kernel L',2);
wire('Shift','Kernel B',1);wire('Delta valve','Kernel B',2);
out('Growth',1,1120,85,'E');out('L',2,1120,200,'Kernel L');out('B',3,1120,415,'Kernel B');
p=[top '/Optimizer'];
ins({'Error','Gain','Trim','E','L','B','Fuel','Bias'},68);
sum2('Window',195,335,'L','B','+-');prod2('Sensitivity',370,300,'Gain','Window');
prod2('Free speed',230,45,'E','Error');
node('Sum','Residual',190,500,{'Fuel','Trim','Bias'},'Inputs','+--','IconShape','rectangular');
prod2('Lag gain',370,420,'Gain','B');prod2('Free fuel',520,405,'Lag gain','Residual');
sum2('Free response',665,110,'Free fuel','Free speed','+-');
node('DotProduct','Gradient',840,130,{'Sensitivity','Free response'});
node('DotProduct','Energy',665,320,{'Sensitivity','Sensitivity'});
con('Penalty',665,440,'Z.rho');sum2('Curvature',840,345,'Energy','Penalty','++');
div2('Correction',1010,195,'Gradient','Curvature');
node('Sum','Request',1180,270,{'Trim','Bias','Correction'},'Inputs','++-','IconShape','rectangular');
out('Raw',1,1350,290,'Request');out('Q',2,1350,435,'Curvature');
p=[top '/Protection'];ins({'Raw','Speed'},140);
rel('Not NaN',140,280,'Speed','Speed','==');
con('Fallback index',140,405,'42660');
choose('Index guard',325,345,'Speed','Not NaN','Fallback index');
node('Saturate','Table domain',480,240,{'Index guard'},'LowerLimit','42660','UpperLimit','45540');
lookup('Surge',650,145,'Table domain','Z.grid','Z.caps(:,1)');
lookup('Thermal',650,270,'Table domain','Z.grid','Z.caps(:,2)');
con('Maximum',650,375,'Z.hi');con('Minimum',860,400,'Z.lo');
node('MinMax','Ceiling',865,205,{'Surge','Thermal','Maximum'},'Function','min','Inputs','3');
node('MinMax','Upper stop',1035,70,{'Raw','Ceiling'},'Function','min','Inputs','2');
node('MinMax','Lower stop',1205,120,{'Upper stop','Minimum'},'Function','max','Inputs','2');
rel('Feasible',1050,650,'Ceiling','Minimum','>=');
out('Command',1,1380,130,'Lower stop');out('SM cap',2,1380,220,'Surge');
out('T4 cap',3,1380,300,'Thermal');out('Bounds OK',4,1380,380,'Feasible');
p=[top '/Valve'];ins({'Command','Metered','Raw'},115);
sum2('Tracking',180,60,'Command','Metered','+-');gain('Slope',340,60,'Tracking','1/Z.lag');
node('Saturate','Rate limit',515,60,{'Slope'},'LowerLimit','-Z.R','UpperLimit','Z.R');
gain('Realized',685,185,'Rate limit','Z.lag');
node('Sum','Unrealized',865,265,{'Raw','Metered','Realized'},'Inputs','+--','IconShape','rectangular');
out('Rate',1,1030,70,'Rate limit');out('Lost',2,1030,290,'Unrealized');out('Free slope',3,1030,400,'Slope');
p=[top '/Bias'];ins({'Error','Lost'},160);
gain('Integral rate',185,55,'Error','0.0002');gain('Tracking gain',185,210,'Lost','10');
sum2('Climb',380,75,'Integral rate','Tracking gain','+-');
node('Abs','Magnitude',200,350,{'Lost'});con('Deadband',210,465,'1e-10');
rel('Limited',385,380,'Magnitude','Deadband','>');
node('Signum','Sign lost',375,250,{'Lost'});node('Signum','Sign error',375,160,{'Integral rate'});
rel('Same sign',535,190,'Sign error','Sign lost','==');
node('Logic','Freeze',675,300,{'Same sign','Limited'},'Operator','AND','Inputs','2');
con('Zero',665,165,'0');choose('Hot',840,245,'Zero','Freeze','Integral rate');
con('Profile',830,80,'Z.hot');choose('Mode',1005,125,'Hot','Profile','Climb');
out('Derivative',1,1175,140,'Mode');
p=[top '/Validity'];ins({'Speed','Raw','Curvature','Bounds','Slope','Bias rate','Lost'},85);
con('Lower',175,105,'42660');con('Upper',175,195,'45540');
rel('Above',345,42,'Speed','Lower','>=');rel('Below',345,125,'Speed','Upper','<=');
node('Logic','In range',505,70,{'Above','Below'},'Operator','AND','Inputs','2');
con('Climb',505,170,'logical(1-Z.hot)');
node('Logic','Domain',670,100,{'In range','Climb'},'Operator','OR','Inputs','2');
con('Floor',270,275,'1e6');rel('Convex',490,255,'Curvature','Floor','>=');
mux('Numeric',340,365,{'Speed','Raw','Curvature','Slope','Bias rate','Lost'});
node('Abs','Absolute',510,400,{'Numeric'});con('Finite max',510,520,'realmax');
rel('Finite',670,425,'Absolute','Finite max','<=');
node('Logic','All finite',820,420,{'Finite'},'Operator','AND','Inputs','1');
node('Logic','Accept',980,240,{'Domain','Convex','Bounds','All finite'},'Operator','AND','Inputs','4');
out('Valid',1,1160,256,'Accept');
p=top;
connect('Schedule',{'Reference','Speed'});wire('Schedule/3','Horizon',1);
connect('Optimizer',{'Schedule/1','Schedule/2','Schedule/4','Horizon/1','Horizon/2','Horizon/3','Metered','Integral'});
connect('Protection',{'Optimizer/1','Schedule/5'});connect('Valve',{'Protection/1','Metered','Optimizer/1'});
connect('Bias',{'Schedule/1','Valve/2'});
connect('Validity',{'Schedule/5','Optimizer/1','Optimizer/2','Protection/4','Valve/3','Bias','Valve/2'});
con('Hold',1200,345,'0');choose('Gate rate',1380,110,'Valve/1','Validity','Hold');
choose('Gate bias',1090,660,'Bias','Validity','Hold');
wire('Gate rate','Metered',1);wire('Gate bias','Integral',1);
con('Invalid',1350,385,'NaN');choose('Gate command',1490,315,'Protection/1','Validity','Invalid');
mux('Signals',1660,315,{'Optimizer/1','Protection/2','Protection/3','Gate command'});
out('Diagnostics',2,1800,355,'Signals');
out('Valid',3,1700,645,'Validity');
p=m;con('Reference',35,105,'Z.n0');con('Speed',35,205,'Z.n0');
connect('MPC',{'Reference','Speed'});
for k=1:3
 names={'Fuel','Diagnostics','Valid'};
 node('ToWorkspace',names{k},590,k*90,{['MPC/' num2str(k)]},'VariableName',['native' names{k}],'SaveFormat','Timeseries','MaxDataPoints','inf');
end
fixture=load(fullfile(root,'stress_setup.mat'),'EM');
ctl=fixture.EM;ctl.mode=1;ctl.h=(1:10)'*.005;ctl.rho=1e6;
ws=get_param(m,'ModelWorkspace');assignin(ws,'Z',block_params(ctl,true));
save_system(m,fullfile(root,[m '.slx']));disp('NATIVE BUILT')
 function sub(n,x,y,w,h)
  add_block('built-in/SubSystem',[p '/' n],'Position',[x y x+w y+h],'BackgroundColor','lightBlue');
 end
 function node(type,n,x,y,src,varargin)
  ht=max(35,16*numel(src));wd=85;
  if strcmp(type,'Mux'),wd=6;end
  if any(strcmp(type,{'Inport','Outport'})),ht=19;wd=35;end
  add_block(['built-in/' type],[p '/' n],'Position',[x y x+wd y+ht],varargin{:});
  connect(n,src);
 end
 function ins(list,gap)
  for ix=1:numel(list),input(list{ix},ix,48+(ix-1)*gap);end
 end
 function input(n,k1,y),node('Inport',n,25,y,{},'Port',num2str(k1));end
 function out(n,k1,x,y,s),node('Outport',n,x,y,{s},'Port',num2str(k1));end
 function con(n,x,y,v),node('Constant',n,x,y,{},'Value',v);end
 function gain(n,x,y,s,v),node('Gain',n,x,y,{s},'Gain',v);end
 function sum2(n,x,y,u,v,op),node('Sum',n,x,y,{u,v},'Inputs',op,'IconShape','rectangular');end
 function prod2(n,x,y,u,v),node('Product',n,x,y,{u,v},'Inputs','**');end
 function div2(n,x,y,u,v),node('Product',n,x,y,{u,v},'Inputs','*/');end
 function rel(n,x,y,u,v,op),node('RelationalOperator',n,x,y,{u,v},'Operator',op);end
 function mux(n,x,y,s),node('Mux',n,x,y,s,'Inputs',num2str(numel(s)));end
 function lookup(n,x,y,s,t,v),node('Lookup',n,x,y,{s},'InputValues',t,'Table',v);end
 function choose(n,x,y,u,c,v),node('Switch',n,x,y,{u,c,v},'Criteria','u2 ~= 0');end
 function connect(n,src)
  for ix=1:numel(src),wire(src{ix},n,ix);end
 end
 function wire(s,n,k1)
  if ~contains(s,'/'),s=[s '/1'];end
  add_line(p,s,[n '/' num2str(k1)],'autorouting','on');
 end
end
