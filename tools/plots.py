"""Render directly from the exported traces, preserving every sample in each window."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
base=root/'controllers200'
def read(f):
    return np.genfromtxt(f,delimiter=',',names=True,encoding='utf-8-sig')
def get(name):return read(base/(name+'.csv'))
colors=['#135DA0','#C04426','#067960','#7848AA','#AD6B00','#374459']
ink='#162F46'
def chart(file,title,legend,panels,palette=colors):
    im=Image.new('RGB',(1740,280+320*len(panels)),'white')
    d=ImageDraw.Draw(im)
    def txt(x,y,s,n=29,c=ink,b=False,anc='lm'):
        d.text((x,y),s,font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',n),fill=c,anchor=anc)
    txt(32,55,title,48,b=True)
    for i,s in enumerate(legend):
        x=42+1660*i/len(legend)
        d.line((x,143,x+47,143),palette[i],8);txt(x+60,143,s,30,palette[i],True)
    for i,(label,t,ys,left,right,bound) in enumerate(panels):
        top=238+i*320;bot=top+218
        mask=(t>=left)&(t<=right)
        y=np.asarray(ys)[:,mask]
        lo,hi=y.min(),y.max()
        if bound!=None:lo=min(lo,bound);hi=max(hi,bound)
        pad=max(.0001,(hi-lo)*.11);lo-=pad;hi+=pad
        X=lambda v:188+(v-left)*1490/(right-left)
        Y=lambda v:bot-218*(v-lo)/(hi-lo)
        txt(188,top-33,label,30,b=True)
        for a in np.linspace(lo,hi,4):
            d.line((188,Y(a),1678,Y(a)),'#D2DDE5',2)
            txt(168,Y(a),f'{a:.{3 if hi-lo<2 else 1 if hi-lo<200 else 0}f}',27,anc='rm')
        for v in np.linspace(left,right,6):
            d.line((X(v),top,X(v),bot),'#DFE7ED',2)
            txt(X(v),bot+28,f'{v:g}',26,anc='mm')
        if bound!=None:d.line((188,Y(bound),1678,Y(bound)),'#BA2E53' if bound else '#8396A5',3)
        for j,a in enumerate(y):
            d.line(list(zip(X(t[mask]),Y(a))),palette[j],4)
    txt(1678,im.height-37,'Time (s)',29,anc='rm')
    im.save(root/'figures'/(file+'.png'))
m=read(root/'mission30/TG200_comparison.csv');t=m['time_s']
chart('mission','Mission context   /   1 Hz samples',['TG200 baseline'],[(s,t,[m[k]],0,1800,None) for s,k in [('Command (kW)','command_kW'),('Shaft speed (rpm)','dynamic_rpm'),('Burner exit (K)','dynamic_T4_K'),('Fuel flow (kg/h)','dynamic_kg_h')]])
a=[get(x) for x in ['MPC','Adaptive','PI_DOB','Hinf','NDI_ESO','PI_RG']]
t=a[0]['mission_s'];names=['MPC','Adaptive','PI + DOB','H-inf','NDI + ESO','PI + RG']
for i in (0,3):
    chart('climb'+str(i),'Climb   /   measured speed minus command',names[i:i+3],
        [(label,t,[x['error_rpm'] for x in a[i:i+3]],l,r,0) for label,l,r in [('Start of shedding (rpm)',219.9,220.9),('End of shedding (rpm)',223.9,224.9),('Start of pickup (rpm)',251.9,252.9),('End of pickup (rpm)',254.9,255.9)]],colors[i:i+3])
a=get('lag_traces');t=a['mission_s']
chart('lag','Adaptive law   /   60 ms fuel valve',['Trial 1','Trial 2','Trial 3'],[('All settings (rpm)',t,[a[k] for k in ['low','middle','high']],218,258,0),('Constant load (rpm)',t,[a[k] for k in ['low','middle','high']],234,236,0),('Lower gains at pickup (rpm)',t,[a[k] for k in ['low','middle']],251.8,253.3,0)])
z=[get('stress_'+n) for n in ('MPC','PI_DOB','Hinf')];t=z[0]['time_s']
for file,title,items in [
 ('recovery','Rapid ramp   /   recovery and reversal',[('Actual speed (rpm)','actual_rpm',.8,3.8,45000),('Tracking error (rpm)','error_rpm',2,4,0),('Bus pickup (rpm error)','error_rpm',4.9,6,0),('End of deceleration (rpm error)','error_rpm',11.9,13,0)]),
 ('headroom','Fuel protection   /   first acceleration',[('Valve flow (kg/s)','fuel_kg_s',.95,3,None),('Nominal margin (%)','margin_pct',1,2,15),('Alternate margin (%)','alt_pct',1,2,15),('Burner exit (K)','T4_K',1.4,2.4,1350)])]:
    chart(file,title,['Scheduled MPC','Quadratic FF + PI + DOB','Scheduled H-inf'],[(s,t,[x[k] for x in z],l,r,b) for s,k,l,r,b in items],[colors[0],colors[1],colors[2]])
x=z[0]
chart('selector','MPC   /   fuel selection at the crossover',['Raw','Surge cap','Thermal cap','Selected','Valve'],[(s,t,[x['raw_lbm_s'],x['surge_cap_lbm_s'],x['T4_cap_lbm_s'],x['limited_lbm_s'],x['fuel_kg_s']/.45359237],l,r,None) for s,l,r in [('Fuel path (lbm/s)',1.15,2.25),('Exit from limiting (lbm/s)',2.14,2.35),('Second intervention (lbm/s)',2.5,2.85)]])

