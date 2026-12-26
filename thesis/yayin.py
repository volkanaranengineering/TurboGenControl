"""Windows, Python 3 ve ReportLab ile öğretici makaleyi diz."""
from pathlib import Path
from PIL import Image
import re
from reportlab.graphics import renderPDF, renderSVG
from reportlab.graphics.shapes import Drawing, String, Line, Rect, PolyLine
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics as fm
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import simpleSplit
from reportlab.lib.pagesizes import A4
from ornek import oku, sayi, root

here = Path(__file__).resolve().parent
for key,name in zip(['A','B','G'],['segoeui','segoeuib','georgiab']):
    fm.registerFont(TTFont(key,'C:/Windows/Fonts/'+name+'.ttf'))
ink,green,red,blue,grey,pale,grid=map(HexColor,['#132E43','#007468','#BC451E','#30568A','#435F71','#EAF5F3','#D6E2E5'])
W,H=A4
L=48
width=W-2*L
data=oku('controllers200/stress_MPC.csv')

def chart(stem):
    d=Drawing(width,162)
    def label(x,y,s,col=ink,anchor='start',font='A'):
        d.add(String(x,y,s,fontName=font,fontSize=9.5,fillColor=col,textAnchor=anchor))
    def line(x,y,u,v,col=grid,w=.65):
        d.add(Line(x,y,u,v,strokeColor=col,strokeWidth=w))
    if stem=='gurbuzluk':
        names={'MPC':'MPC','PI_DOB':'İleri besleme + PI + DOB','NDI_ESO':'Tersleme + gözlemci','Hinf':'H∞','Adaptive':'Uyarlamalı','PI_RG':'Düzenleyicili PI'}
        for i,row in enumerate(sorted(oku('controllers200/six_summary.csv'),key=lambda r:float(r['worst_RMSE_rpm']))):
            y=141-i*25
            v=float(row['worst_RMSE_rpm'])
            label(0,y,names[row['controller']])
            d.add(Rect(119,y-2,v*8.5,11,fillColor=green if i==0 else blue,strokeColor=None))
            label(127+v*8.5,y,sayi(v,3))
    else:
        speed=stem=='hiz'
        lo,hi,bot,top=(0,3,42800,45200) if speed else (1.2,2.2,.041,.057)
        X=lambda x:53+(x-lo)/(hi-lo)*(width-68)
        Y=lambda y:24+(y-bot)/(top-bot)*106
        series=[('command_rpm','Hız referansı',red),('actual_rpm','Mil hızı',green)] if speed else [('surge_cap_lbm_s','Pompaj',blue),('T4_cap_lbm_s','Sıcaklık',red),('limited_lbm_s','Komut',green)]
        label(0,146,'dev/dak' if speed else 'lbm/s',grey)
        for t in ([43000,43500,44000,44500,45000] if speed else [.042,.045,.048,.051,.054]):
            label(47,Y(t)-3,sayi(t,0 if speed else 3),grey,'end')
            line(X(lo),Y(t),X(hi),Y(t))
        for i in range(7 if speed else 6):
            t=lo+i*(.5 if speed else .2)
            label(X(t),7,sayi(t,1 if speed else 2),grey,'middle')
        label(0,7,'Süre (s)',grey)
        for i,(field,name,col) in enumerate(series):
            x=92+i*124
            line(x,149,x+18,149,col,2)
            label(x+24,146,name,col,font='B')
            pts=[]
            for r in data:
                t=float(r['time_s'])
                if lo<=t<=hi:pts.extend([X(t),Y(float(r[field]))])
            d.add(PolyLine(pts,strokeColor=col,strokeWidth=2 if i==2 else 1.5,strokeDashArray=[5,3] if i==2 else None))
        t=1.5 if speed else 1.675
        line(X(t),24,X(t),130,grey)
        label(X(t)+6,132,'1,5 s' if speed else '1,675 s',ink)
    svg=renderSVG.drawToString(d).replace('<title>...</title>', '<title>TG200 / '+stem+'</title>')
    svg=svg.replace('font-family: A;', 'font-family: Arial, sans-serif;').replace('font-family: B;', 'font-family: Arial, sans-serif;font-weight:bold;')
    (here/(stem+'.svg')).write_text(svg,encoding='utf8')
    return d

article=(here/'OGRETICI.md').read_text(encoding='utf-8-sig')
title=article.splitlines()[0][2:]
pdf=Canvas(str(here/'TG200-Ogretici.pdf'),pagesize=A4,invariant=True)
pdf.setTitle(title)
pdf.setAuthor('TurboGenControl')
def text(x,y,s,f='A',size=10,col=ink):
    assert all(ord(c) in fm.getFont(f).face.charToGlyph for c in s),s
    assert x+fm.stringWidth(s,f,size)<W-28,s
    pdf.setFont(f,size)
    pdf.setFillColor(col)
    pdf.drawString(x,H-y,s)
def box(x,y,w,h,col):
    pdf.setFillColor(col)
    pdf.rect(x,H-y-h,w,h,fill=1,stroke=0)
def link(dest,x,y,w,h):
    if not dest.startswith('https://'):
        dest='https://github.com/volkanaranengineering/TurboGenControl/blob/main/'+(here/dest).resolve().relative_to(root).as_posix()
    pdf.linkURL(dest,(x,H-y-h,x+w,H-y),relative=0,thickness=0)
pages=article.split('\n## ')[1:]
for page,body in enumerate(pages,1):
    heading,*paras=body.strip().split('\n\n')
    pdf.bookmarkPage(str(page))
    pdf.addOutlineEntry(heading,str(page))
    box(L,26,width,2,green)
    text(L,46,'TG200    /    KONTROL SİSTEMLERİ', 'B',9,green)
    text(409,46,'UYGULAMALI İNCELEME     /     '+str(page).zfill(2),'B',8.5,grey)
    text(L,810,'TurboGenControl    /    '+title,'A',9,grey)
    text(516,810,f'{page}  /  {len(pages)}','B',9,green)
    box(L,793,width,1,grid)
    y=69
    if page==1:
        text(L,87,title,'G',21)
        y=104
    assert fm.stringWidth(heading,'G',17)<width,heading
    text(L,y+15,heading,'G',15 if page==1 else 17,green if page==1 else ink)
    y+=30
    for p in paras:
        if p.startswith('### '):
            y+=4
            text(L,y+12,p[4:],'B',12,green)
            y+=20
            continue
        if p.startswith('![') and p.endswith('.png)'):
            caption,dest=re.fullmatch(r'!\[(.*?)\]\((.*?)\)',p).groups()
            path=(here/dest).resolve()
            with Image.open(path) as im:
                scale=min(width/im.width, (268 if page==17 else 250)/im.height)
                w,h=im.width*scale,im.height*scale
            xx=L+(width-w)/2
            pdf.drawImage(str(path),xx,H-y-h,w,h)
            link(dest,xx,y,w,h)
            y+=h+11
            text(L,y,caption,'A',9,grey)
            y+=15
            continue
        if p.startswith('!['):
            caption,stem=re.match(r'!\[(.*?)\]\((.*?)\.svg\)',p).groups()
            renderPDF.draw(chart(stem),pdf,L,H-y-162)
            y+=166
            text(L,y+9,caption,'A',9,grey)
            y+=25
            continue
        note=p.startswith('> ')
        eq=p.startswith(chr(96))
        refs=p.startswith('[')
        if note:p=p[2:]
        if eq:p=p.strip(chr(96))
        parts=re.findall(r'\[([^\]]+)\]\(([^)]+)\)',p)
        if len(parts)>1:
            x=L
            for name,dest in parts:
                n=fm.stringWidth(name,'B',9)
                text(x,y+10,name,'B',9,green)
                link(dest,x,y,n,15)
                x+=n+17
            y+=22
            continue
        if parts:p=re.sub(r'\[([^\]]+)\]\(([^)]+)\)',r'\1',p)
        size=9.6 if refs else 10.8 if note else (10.65 if page>=6 else 11.6)
        lead=size*(1.35 if page>=6 else 1.43)
        pad=10 if note or eq else 0
        lines=[p] if eq else simpleSplit(p,'A',size,width-2*pad)
        assert all(fm.stringWidth(line,'A',size)<=width-2*pad+0.01 for line in lines)
        h=len(lines)*lead+pad*1.4
        if pad:
            box(L,y,width,h,pale)
            box(L,y,2,h,green)
        if parts:link(parts[0][1],L,y,width,h)
        for i,s in enumerate(lines):
            text(L+pad,y+size+lead*i+pad*.6,s,'A',size,green if refs else ink)
        y+=h+(7 if page>=6 else 10)
    print(page,round(y))
    assert y<793, (page,y)
    pdf.showPage()
pdf.save()
