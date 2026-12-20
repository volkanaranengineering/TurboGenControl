"""Render directly from the exported traces, preserving every sample in each window."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
root=Path(__file__).resolve().parents[1]
base=root/'controllers200'
dest=root/'figures/tr'
dest.mkdir(exist_ok=True)
def read(f):
    return np.genfromtxt(f,delimiter=',',names=True,encoding='utf-8-sig')
def get(name):return read(base/(name+'.csv'))
colors=['#135DA0','#C04426','#067960','#7848AA','#AD6B00','#374459']
ink='#162F46'
def chart(file,title,legend,panels,palette=colors):
    im=Image.new('RGB',(1740,280+320*len(panels)),'white')
    d=ImageDraw.Draw(im)
    def txt(x,y,s,n=29,c=ink,b=False,anc='lm'):
        d.text((x,y),s.replace('.', ','),font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',n),fill=c,anchor=anc)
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
    txt(1678,im.height-37,'Zaman (s)',29,anc='rm')
    im.save(dest/(file+'.png'))
m=read(root/'mission30/TG200_comparison.csv');t=m['time_s']
chart('mission','Görev profili   /   1 Hz örnekleme',['TG200 referans modeli'],[(s,t,[m[k]],0,1800,None) for s,k in [('Güç talebi (kW)','command_kW'),('Mil hızı (dev/dak)','dynamic_rpm'),('Yanma odası çıkış sıcaklığı (K)','dynamic_T4_K'),('Yakıt debisi (kg/h)','dynamic_kg_h')]])
a=[get(x) for x in ['MPC','Adaptive','PI_DOB','Hinf','NDI_ESO','PI_RG']]
t=a[0]['mission_s'];names=['MPC','Uyarlamalı','PI + DOB','H∞','Tersleme + ESO','Düzenleyicili PI']
for i in (0,3):
    chart('climb'+str(i),'Tırmanış   /   Gerçek mil hızı ile referans arasındaki fark',names[i:i+3],
        [(label,t,[x['error_rpm'] for x in a[i:i+3]],l,r,0) for label,l,r in [('Yük atma başlangıcı (dev/dak)',219.9,220.9),('Yük atma sonu (dev/dak)',223.9,224.9),('Yük alma başlangıcı (dev/dak)',251.9,252.9),('Yük alma sonu (dev/dak)',254.9,255.9)]],colors[i:i+3])
a=get('lag_traces');t=a['mission_s']
chart('lag','Uyarlamalı kontrol   /   Valf zaman sabiti 60 ms',['Birinci ayar','İkinci ayar','Üçüncü ayar'],[('Tüm ayarlarda hız hatası (dev/dak)',t,[a[k] for k in ['low','middle','high']],218,258,0),('Sabit yükte hız hatası (dev/dak)',t,[a[k] for k in ['low','middle','high']],234,236,0),('Yük alırken düşük kazançlarda hız hatası (dev/dak)',t,[a[k] for k in ['low','middle']],251.8,253.3,0)])
z=[get('stress_'+n) for n in ('MPC','PI_DOB','Hinf')];t=z[0]['time_s']
for file,title,items in [
 ('recovery','Hızlı ivmelenme   /   Toparlanma ve yavaşlama',[('Gerçek mil hızı (dev/dak)','actual_rpm',.8,3.8,45000),('İzleme hatası (dev/dak)','error_rpm',2,4,0),('Yük alma sırasında hız hatası (dev/dak)','error_rpm',4.9,6,0),('Yavaşlama sonundaki hız hatası (dev/dak)','error_rpm',11.9,13,0)]),
 ('headroom','İlk ivmelenmede yakıt debisi ve işletme sınırları',[('Valften geçen yakıt debisi (kg/s)','fuel_kg_s',.95,3,None),('Nominal pompaj marjı (%)','margin_pct',1,2,15),('Alternatif pompaj marjı (%)','alt_pct',1,2,15),('Yanma odası çıkış sıcaklığı (K)','T4_K',1.4,2.4,1350)])]:
    chart(file,title,['Hıza bağlı MPC','İleri besleme + PI + DOB','Hıza bağlı H∞'],[(s,t,[x[k] for x in z],l,r,b) for s,k,l,r,b in items],[colors[0],colors[1],colors[2]])
x=z[0]
chart('selector','MPC   /   Sınırlayıcılar arasında geçiş',['Talep','Pompaj sınırı','Isıl sınır','Seçilen','Valf'],[(s,t,[x['raw_lbm_s'],x['surge_cap_lbm_s'],x['T4_cap_lbm_s'],x['limited_lbm_s'],x['fuel_kg_s']/.45359237],l,r,None) for s,l,r in [('Yakıt debisi (lbm/s)',1.15,2.25),('Sınırlamadan çıkış (lbm/s)',2.14,2.35),('İkinci müdahale (lbm/s)',2.5,2.85)]])

mat=np.genfromtxt(base/'six_cases.csv',delimiter=',',names=True,dtype=None,encoding='utf-8-sig').reshape(9,6)
data=mat.ravel()
titles=['Hıza bağlı MPC','Uyarlamalı','İleri besleme + PI + DOB','Hıza bağlı H∞','Tersleme + ESO','Düzenleyicili PI']
cases=['Nominal','Eylemsizlik −%20','Eylemsizlik +%20','Valf 60 ms','AİD −%5','AİD +%5','Gürültü 2 dev/dak','Yük kestirimi −%5','Yük kestirimi +%5']
im=Image.new('RGB',(1880,1200),'white')
d=ImageDraw.Draw(im)
ink='#112D40';muted='#456071'
def label(x,y,s,size=23,c=ink,b=False,anchor='lm'):
    font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',size)
    d.text((x,y),s.replace('.', ','),font=font,fill=c,anchor=anchor)
label(56,60,'TG200    /    Parametre değişimlerinde hız izleme başarımı',43,b=True)
label(58,121,'Tırmanış 218–258 s     |     200 → 180 → 200 kW     |     400 Hz     |     Her deneyde tek bir girdi veya parametre değiştirilmiştir',26,muted)
for y,key,heading in [(198,'RMSE_rpm','Hız hatasının RMSE değeri  /  dev/dak'),(630,'peak_rpm','En büyük mutlak hız hatası  /  dev/dak')]:
    label(58,y,heading,31,b=True)
    for j,name in enumerate(cases):
        x=342+j*165
        label(x+80,y+56,name,16,muted,True,'mm')
        values=mat[key][j]
        for i,val in enumerate(values):
            yy=y+82+49*i
            best=val==min(values)
            z=(val-min(values))/max(1e-9,np.ptp(values))
            fill='#096960' if best else tuple(round(a*(1-z)+b*z) for a,b in zip((230,245,244),(255,222,191)))
            d.rectangle((x,yy,x+160,yy+44),fill)
            label(x+80,yy+21,f'{val:.3f}',23,'white' if best else ink,best,'mm')
            if j==0:label(58,yy+21,titles[i],22,ink,True)
label(58,1057,'Koyu yeşil her sütundaki en küçük hatayı gösterir   /   Renk ölçeği her sütun için ayrıdır',23,muted)
label(58,1105,f"54 benzetim    /    En yüksek T4 {max(data['max_T4_K']):.1f} K    /    En düşük nominal marj %{min(data['min_margin_pct']):.2f}    /    En düşük alternatif marj %{min(data['min_alt_pct']):.2f}",25,ink,True)
label(58,1154,'Değerlendirme eşikleri 1 350 K ve %15   /   Her iki kompresör eğrisi de modelden elde edilmiştir',23,muted)
im.save(dest/'six_comparison.png')

names=['Hıza bağlı MPC','İleri besleme + PI + DOB','Hıza bağlı H∞']
colors=['#1352AE','#BB510C','#01816A']

t=get('stress_MPC')['time_s']
data=[get('stress_'+n) for n in ('MPC','PI_DOB','Hinf')]
summary=get('stress_results')
im=Image.new('RGB',(1620,1420),'white')
d=ImageDraw.Draw(im)
ink='#142F45';gray='#466375'
def label(x,y,s,size=23,c=ink,b=False,anchor='lm'):
    d.text((x,y),s.replace('.', ','),font=ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',size),fill=c,anchor=anchor)
label(62,55,'TG200    /    Hızlı ivmelenme, yük alma ve yük atma',43,b=True)
label(63,113,'20 000 ft   |   ISA +20 °C   |   0,5 saniyede 43 000 → 45 000 dev/dak   |   150–200 kW   |   400 Hz',26,gray)
for i,(n,c,r) in enumerate(zip(names,colors,summary)):
    x=65+i*510
    label(x,178,n,26,c,True)
    label(x,220,f"RMSE {r['RMSE_rpm']:.1f} dev/dak    Tepe {r['peak_abs_rpm']:.1f} dev/dak",22)
X=lambda s:270+1280*s/15
for y,title,key,unit,lo,hi,limit in [
 (270,'Güç talebi','load_kW','kW',140,210,None),
 (475,'Hız hatası','error_rpm','dev/dak',-1600,400,0),
 (690,'Pompaj marjı','margin_pct','%',12,48,15),
 (905,'Çıkış sıcaklığı T4','T4_K','K',920,1380,1350)]:
    Y=lambda v:y+155*(hi-v)/(hi-lo)
    label(62,y+48,title,24,b=True);label(62,y+86,unit,21,gray)
    for s in range(0,16,3):d.line((X(s),y,X(s),y+155),'#DFE7EB',2)
    for v in np.linspace(lo,hi,3):
        d.line((X(0),Y(v),X(15),Y(v)),'#DFE7EB',2);label(X(0)-10,Y(v),f'{v:g}',19,gray,anchor='rm')
    if limit is not None:d.line((X(0),Y(limit),X(15),Y(limit)),'#C13558' if limit else gray,2)
    for a,c in zip(data,colors):
        assert min(a[key])>=lo and max(a[key])<=hi,(key,min(a[key]),max(a[key]))
        d.line(list(zip(X(t),Y(a[key]))),c if key!='load_kW' else ink,3)
label(62,1120,'Sınırlama',24,b=True)
for i,(key,c,desc) in enumerate([('surge_active','#694DA6','Pompaj marjı (en az %15)'),('thermal_active','#DB7833','T4 (en çok 1 350 K)')]):
    x=270+440*i; d.rectangle((x,1108,x+25,1132),c);label(x+38,1120,desc,22)
    for j,a in enumerate(data):
        y=1165+48*j
        if i==0:
            label(62,y+13,['MPC','FF + PI + DOB','H∞'][j],21,colors[j],True)
            d.rectangle((X(0),y,X(15),y+26),'#EFF3F6')
        edge=np.diff(np.r_[0,a[key],0])
        for l,r in zip(np.where(edge==1)[0],np.where(edge==-1)[0]):
            d.rectangle((X(t[l]),y,X(t[min(r,len(t)-1)]),y+26),c)
for s in range(0,16,3):label(X(s),1330,f'{s} s',22,gray,anchor='mm')
label(62,1385,'Kırmızı çizgiler işletme sınırlarını, renkli şeritler ise yakıt talebinin etkin sınırı aştığı zaman aralıklarını gösterir',22,gray)
im.save(dest/'stress_comparison.png')
