from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont

root=Path(__file__).parent
def read(f):
    return np.genfromtxt(root/(f+'.csv'),delimiter=',',names=True,dtype=None,encoding='utf-8-sig')
cycle=read('stress_cycle')
data=[read('stress_'+s) for s in ['MPC','PI_DOB','Hinf']]
summary=read('stress_results')
t=cycle['time_s']
names=['Scheduled MPC','Quadratic FF + PI + DOB','Scheduled H-inf']
colors=['#1352AE','#BB510C','#01816A']
for a,b in zip(data,summary):
    assert np.allclose(a['time_s'],t) and np.allclose(a['command_rpm'],cycle['rpm_cmd'])
    assert max(abs(a['load_kW']-cycle['demand_kW']))<.2
    e=a['actual_rpm']-a['command_rpm']
    assert np.allclose([np.mean(e**2)**.5,max(abs(e)),min(a['margin_pct']),max(a['T4_K'])],
                       [b['RMSE_rpm'],b['peak_abs_rpm'],b['min_margin_pct'],b['max_T4_K']])
    assert np.sum(a['margin_pct']<15)==b['margin_bad_samples']
    assert np.sum(a['T4_K']>1350)==b['T4_bad_samples']
    for key in ('surge','thermal'):
        assert np.isclose(np.sum(a[key+'_active'][:-1])/400,b[key+'_active_s']) and b[key+'_active_s']>0
im=Image.new('RGB',(1620,1420),'white')
d=ImageDraw.Draw(im)
ink='#142F45';gray='#466375'
def label(x,y,s,size=23,c=ink,b=False,anchor='lm'):
    d.text((x,y),s,font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',size),fill=c,anchor=anchor)
label(62,55,'TG200    /    Rapid acceleration and load reversal',43,b=True)
label(63,113,'20,000 ft   |   ISA +20 C   |   43,000 to 45,000 rpm in 0.5 s   |   150 to 200 kW   |   400 Hz',26,gray)
for i,(n,c,r) in enumerate(zip(names,colors,summary)):
    x=65+i*510
    label(x,178,n,26,c,True)
    label(x,220,f"RMSE {r['RMSE_rpm']:.1f} rpm    Peak {r['peak_abs_rpm']:.1f} rpm",22)
X=lambda s:270+1280*s/15
for y,title,key,unit,lo,hi,limit in [
 (270,'Bus demand','load_kW','kW',140,210,None),
 (475,'Speed error','error_rpm','rpm',-1600,400,0),
 (690,'Surge margin','margin_pct','%',12,48,15),
 (905,'Burner exit T4','T4_K','K',920,1380,1350)]:
    Y=lambda v:y+155*(hi-v)/(hi-lo)
    label(62,y+48,title,24,b=True);label(62,y+86,unit,21,gray)
    for s in range(0,16,3):d.line((X(s),y,X(s),y+155),'#DFE7EB',2)
    for v in np.linspace(lo,hi,3):
        d.line((X(0),Y(v),X(15),Y(v)),'#DFE7EB',2);label(X(0)-10,Y(v),f'{v:g}',19,gray,anchor='rm')
    if limit is not None:d.line((X(0),Y(limit),X(15),Y(limit)),'#C13558' if limit else gray,2)
    for a,c in zip(data,colors):
        assert min(a[key])>=lo and max(a[key])<=hi,(key,min(a[key]),max(a[key]))
        d.line(list(zip(X(t),Y(a[key]))),c if key!='load_kW' else ink,3)
label(62,1120,'Fuel limiting',24,b=True)
for i,(key,c,desc) in enumerate([('surge_active','#694DA6','Surge guard (15% floor)'),('thermal_active','#DB7833','T4 guard (1,350 K ceiling)')]):
    x=270+440*i; d.rectangle((x,1108,x+25,1132),c);label(x+38,1120,desc,22)
    for j,a in enumerate(data):
        y=1165+48*j
        if i==0:
            label(62,y+13,['MPC','FF + PI + DOB','H-inf'][j],21,colors[j],True)
            d.rectangle((X(0),y,X(15),y+26),'#EFF3F6')
        edge=np.diff(np.r_[0,a[key],0])
        for l,r in zip(np.where(edge==1)[0],np.where(edge==-1)[0]):
            d.rectangle((X(t[l]),y,X(t[min(r,len(t)-1)]),y+26),c)
for s in range(0,16,3):label(X(s),1330,f'{s} s',22,gray,anchor='mm')
label(62,1385,'Red lines mark the screening thresholds. Colored bars show when the fuel request exceeded the governing ceiling.',22,gray)
im.save(root/'stress_comparison.png')
im.resize((810,710),Image.Resampling.LANCZOS).save(root/'stress_preview.png')
