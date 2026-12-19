from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).parent
read=lambda f: np.genfromtxt(root/f,delimiter=',',names=True)
data=[read(f+'.csv') for f in ('MPC','Adaptive','PI_DOB')]
best=read('best.csv')
t=data[0]['mission_s']
assert len(t)==16001 and np.allclose(np.diff(t),.0025)
ink='#102D43'
grey='#536C7B'
colors=['#1257AF','#AE4C13','#00806C']
im=Image.new('RGB',(1600,1040),'white')
d=ImageDraw.Draw(im)
def label(x,y,s,size=22,c=ink,b=False,anchor='lm'):
    d.text((x,y),s,fill=c,font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',size),anchor=anchor)
label(64,56,'TG200    /    Climb load rejection and recovery',42,b=True)
label(66,112,'200 to 180 kW at 220-224 s    |    180 to 200 kW at 252-255 s    |    Speed error = measured - commanded',25,grey)
for i,(a,b,n,c) in enumerate(zip(data,best,['Scheduled MPC','Adaptive quadratic','Quadratic FF + PI + DOB'],colors)):
    assert np.allclose(a['mission_s'],t) and np.allclose(a['rpm']-a['reference_rpm'],a['error_rpm'])
    assert np.isclose(np.mean(a['error_rpm']**2)**.5,b['RMSE_rpm'])
    assert min(a['margin_pct'])>=15 and max(a['T4_K'])<=1350
    label(66+490*i,178,n,25,c,True)
    label(66+490*i,218,f"RMSE {b['RMSE_rpm']:.3f} rpm     Peak {b['peak_abs_rpm']:.3f} rpm",21)
def panel(x,y,w,h,lo,hi,key,title,lim=None):
    label(x,y-40,title,24,b=True)
    X=lambda a:x+(a-lo)*w/(hi-lo)
    mask=(t>=lo)&(t<=hi)
    Y=lambda v:y+h*(top-v)/(top-bot)
    vals=np.array([a[key][mask] for a in data])
    if key=='margin_pct':
        top,bot=30,5

    elif key=='error_rpm':
        top=1.10*best['peak_abs_rpm'].max()
        bot=-top
    else:
        top=max(vals.max(),lim)
        bot=min(vals.min(),lim)
        top,bot=top+.09*(top-bot),bot-.09*(top-bot)
    for left,right in [(220,224),(252,255)]:
        if lo<=left<=hi:d.rectangle((X(left),y,X(right),y+h),'#EDF3F8')
    for v in np.linspace(bot,top,5):
        d.line((x,Y(v),x+w,Y(v)),'#D6E0E7',1)
        label(x-12,Y(v),f'{v:.2f}' if lim is None else f'{v:.1f}',18,grey,anchor='rm')
    for v in np.linspace(lo,hi,5):label(X(v),y+h+23,f'{v:g} s',18,grey,anchor='mm')
    if lim is not None:
        d.line((x,Y(lim),x+w,Y(lim)),'#AB3250',3)
    if key=='margin_pct':
        for a,c in zip(data,colors):
            d.line(list(zip(X(t[mask]),Y(a['sensitivity_pct'][mask]))),c,3)
    for v,c in zip(vals,colors):d.line(list(zip(X(t[mask]),Y(v))),c,3)
panel(135,326,595,255,218,230,'error_rpm','Shedding   /   rpm')
panel(910,326,595,255,250,258,'error_rpm','Pickup   /   rpm')
panel(135,718,595,195,218,258,'T4_K','Burner exit T4   /   1,350 K ceiling',1350)
panel(910,718,595,195,218,258,'margin_pct','Modeled surge margin   /   15% floor',15)
label(65,1000,'Red lines mark limits. The upper margin trace uses the nominal curve, the lower one the sensitivity curve.',22,grey)
im.save(root/'comparison.png')
