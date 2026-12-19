"""Check the MATLAB exports, tabulate extremes and draw the TG200 scorecard."""
import csv
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

root=Path(__file__).parent
def read(name):
    return np.genfromtxt(root/(name+'.csv'),names=True,delimiter=',',dtype=None,encoding='utf-8-sig')
data=read('six_cases')
tune=read('six_tuning')
assert len(data)==54 and len(tune)==18 and all(data['residual']<=1e-9)
assert np.array_equal(data['mode'],np.tile(np.arange(1,7),9))
assert np.array_equal(data['case_id'],np.repeat(np.arange(9),6))
mat=data.reshape(9,6)
titles=['Scheduled MPC','Adaptive quadratic','Quadratic + PI + DOB','Scheduled H-inf','NDI + ESO','PI + governor']
cases=['Nominal','Inertia -20%','Inertia +20%','Valve 60 ms','LHV -5%','LHV +5%','Noise 2 rpm','Load est. -5%','Load est. +5%']
with (root/'six_summary.csv').open('w',newline='') as f:
    writer=csv.writer(f)
    writer.writerow('controller trial nominal_RMSE_rpm nominal_peak_rpm worst_RMSE_rpm worst_RMSE_case worst_peak_rpm worst_peak_case worst_peak_time_s max_T4_K min_margin_pct min_alt_pct max_alt_pct T4_violations margin_violations cap_samples mean_varied_RMSE_rpm worst_after_2s_RMSE_rpm'.split())
    for i,col in enumerate(mat.T):
        n=col[0]
        t=tune[(tune['mode']==i+1)&(tune['pass']==1)]
        assert np.all(col['trial']==t['trial'][t['RMSE_rpm'].argmin()])
        trace=read(n['controller'])
        assert len(trace)==16001 and np.allclose(trace['mission_s'],np.linspace(218,258,16001))
        err=trace['rpm']-trace['reference_rpm']
        assert np.allclose([np.sqrt(np.mean(err**2)),abs(err).max(),trace['T4_K'].max(),trace['margin_pct'].min()],
                           [n['RMSE_rpm'],n['peak_rpm'],n['max_T4_K'],n['min_margin_pct']])
        r=col[1:][col[1:]['RMSE_rpm'].argmax()]
        p=col[1:][col[1:]['peak_rpm'].argmax()]
        writer.writerow([n['controller'],n['trial'],n['RMSE_rpm'],n['peak_rpm'],r['RMSE_rpm'],r['scenario'],
                         p['peak_rpm'],p['scenario'],p['peak_time_s'],max(col['max_T4_K']),min(col['min_margin_pct']),
                         min(col['min_alt_pct']),max(col['max_alt_pct']),sum(col['T4_violations']),sum(col['margin_violations']),
                         sum(col['cap_samples']),np.mean(col[1:]['RMSE_rpm']),max(col[1:]['late_RMSE_rpm'])])
im=Image.new('RGB',(1880,1200),'white')
d=ImageDraw.Draw(im)
ink='#112D40';muted='#456071'
def label(x,y,s,size=23,c=ink,b=False,anchor='lm'):
    font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',size)
    d.text((x,y),s,font=font,fill=c,anchor=anchor)
label(56,60,'TG200    /    Speed tracking under parameter variations',43,b=True)
label(58,121,'Climb 218-258 s     |     200 to 180 to 200 kW     |     400 Hz     |     Each column changes one input or parameter',26,muted)
for y,key,heading in [(198,'RMSE_rpm','Speed RMSE  /  rpm'),(630,'peak_rpm','Peak absolute speed error  /  rpm')]:
    label(58,y,heading,31,b=True)
    for j,name in enumerate(cases):
        x=342+j*165
        label(x+80,y+56,name,20,muted,True,'mm')
        values=mat[key][j]
        for i,val in enumerate(values):
            yy=y+82+49*i
            best=val==min(values)
            z=(val-min(values))/max(1e-9,np.ptp(values))
            fill='#096960' if best else tuple(round(a*(1-z)+b*z) for a,b in zip((230,245,244),(255,222,191)))
            d.rectangle((x,yy,x+160,yy+44),fill)
            label(x+80,yy+21,f'{val:.3f}',23,'white' if best else ink,best,'mm')
            if j==0:label(58,yy+21,titles[i],22,ink,True)
label(58,1057,'Dark green marks the smallest error in each column. Shading is relative within each column.',23,muted)
label(58,1105,f"All 54 runs    /    Peak T4 {max(data['max_T4_K']):.1f} K    /    Minimum nominal margin {min(data['min_margin_pct']):.2f}%    /    Minimum alternate margin {min(data['min_alt_pct']):.2f}%",25,ink,True)
label(58,1154,'Limits used for screening are 1,350 K and 15%. Both compressor curves are model estimates.',23,muted)
im.save(root/'six_comparison.png')
im.resize((940,600),Image.Resampling.LANCZOS).save(root/'six_preview.png')
