function [s,y]=mpc_frame(s,m,now_us,approved)
% Logical receiver tick, also called with an empty message at deadline expiry.
% approved is the independently supplied profile, never taken from the packet.
if isempty(s)
 s=struct('mode','INHIBIT','mask',0,'last',-1,'time',-1,'armed',false);
end
y=struct('valid',false,'trip',false,'cmd',NaN,'dx',zeros(10,1), ...
 'mask',0,'detail','INHIBIT','raw',NaN,'caps',[NaN NaN]);
mask=0;complete=isstruct(m) && isscalar(m) && all(isfield(m, ...
 {'r','n','P','time','seq','health','sync','reset','protect','profile','x'}));
if ~complete
 mask=1;
else
 if ~isequal(m.profile,approved),mask=mask+2;end
 if ~isequal(m.health,true(1,3)) || ~scalar(m.n) || ~scalar(m.r) || ~scalar(m.P) ...
   || ~isequal(size(m.x),[10 1]) || ~isa(m.x,'double') || ~isreal(m.x) || any(~isfinite(m.x))
  mask=mask+4;
 end
 if ~tick(now_us) || ~tick(m.time) || ~tick(m.seq) || m.seq<=s.last || ...
     m.time<=s.time || m.time>now_us || now_us-m.time>2500
  mask=mask+8;
 else
  s.last=m.seq;s.time=m.time;
 end
 if ~isequal(m.protect,false) || ~islogical(m.reset) || ~isscalar(m.reset),mask=mask+16;end
 if ~isequal(m.sync,true) && (strcmp(s.mode,'RUN') || ~isequal(m.sync,false))
  mask=mask+32;
 end
 if mask==0
  if approved.hot
   u=(m.P-175)/25;
   inside=m.P>=150 && m.P<=200 && m.r>=43000 && m.r<=45000;
  else
   u=(m.P-190)/10;
   inside=m.P>=171 && m.P<=210 && abs(m.r-approved.n0)<=125;
  end
  if ~inside
   mask=64;
  else
   o=mpc_law(approved,m.x,m.n,m.r,u,approved.hot);
   if o.rejected,mask=128;y.detail=o.reason;end
  end
 end
end
if mask~=0
 if ~strcmp(s.mode,'TRIP'),s.mask=mask;end
 s.mode='TRIP';s.armed=false;
elseif strcmp(s.mode,'TRIP')
 if ~m.reset,s.armed=true;end
 if m.reset && s.armed && isequal(m.sync,true)
  s.mode='INHIBIT';s.mask=0;s.armed=false;
 end
elseif isequal(m.sync,true)
 s.mode='RUN';
 y.valid=true;y.cmd=o.cmd;y.raw=o.raw;y.caps=o.caps;y.dx=o.dx;y.detail='OK';
end
y.mask=s.mask;y.trip=strcmp(s.mode,'TRIP');
if y.trip && strcmp(y.detail,'INHIBIT'),y.detail='TRIP';end
end
function ok=scalar(x)
ok=isa(x,'double') && isscalar(x) && isreal(x) && isfinite(x);
end
function ok=tick(x)
ok=scalar(x) && x>=0 && x<flintmax && x==floor(x);
end
