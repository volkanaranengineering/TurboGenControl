"""Single-source publication. Run after plots.py from an audited result set."""
from pathlib import Path
from xml.sax.saxutils import escape
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics as fm
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.styles import ParagraphStyle
from reportlab.platypus import Paragraph
from reportlab.lib.colors import HexColor
from PIL import Image
from itertools import groupby
import re
root=Path(__file__).resolve().parents[1]
import sys
tr='--tr' in sys.argv
src=(root/('thesis/study.tr.txt' if tr else 'thesis/study.txt')).read_text(encoding='utf-8-sig')
pages=[s.strip().splitlines() for s in re.split('^# ',src,flags=re.M) if s.strip()]
for name,file in [('body','cambria.ttc'),('head','segoeuib.ttf'),('reg','segoeui.ttf'),('math','cambria.ttc')]:
    fm.registerFont(TTFont(name,'C:/Windows/Fonts/'+file))
for font in ('body','math'):
    print(font,'missing',sorted(c for c in set(src) if ord(c)>127 and ord(c) not in fm.getFont(font).face.charWidths))
ink='#162E49';teal='#006E67';gray='#435F73';pale='#E9F5F3'
W,H=612,858
c=Canvas(str(root/('thesis/TurboGenControl-TR.pdf' if tr else 'thesis/TurboGenControl.pdf')),pagesize=(W,H),invariant=1)
c.setTitle('TG200’de yakıt debisiyle mil hızı kontrolü' if tr else 'TG200 fuel-to-speed control | Second review');c.setAuthor('TurboGenControl')
def line(x,y,s,font='reg',size=10,col=ink,right=False):
    c.setFillColor(HexColor(col));c.setFont(font,size)
    (c.drawRightString if right else c.drawString)(x,y,s)
def rect(x,y,w,h,color):
    c.setFillColor(HexColor(color));c.rect(x,y,w,h,stroke=0,fill=1)
def par(s,x,y,w,font,sz,col=ink):
    style=ParagraphStyle('p',fontName=font,fontSize=sz,leading=1.33*sz,textColor=HexColor(col))
    p=Paragraph(escape(s),style);_,h=p.wrap(w,H);p.drawOn(c,x,y-h);return y-h
def block(s):return 'table' if s.startswith('|') else 'eq' if s.startswith('> ') else 'other'
def body(page,scale):
    y=748
    for kind,ls in groupby(page[1:],block):
        ls=list(ls)
        if kind=='table':
            cells=[s[1:].split('|') for s in ls]
            widths=[max(fm.stringWidth(row[j],'head',10) for row in cells)+18 for j in range(len(cells[0]))]
            widths=[w*514/sum(widths) for w in widths]
            for i,row in enumerate(cells):
                h=22*scale;y-=h
                rect(49,y,514,h,ink if not i else ('#EDF3F6' if i%2 else '#F7FAFC'))
                x=49
                for w,v in zip(widths,row):
                    font='head' if not i else 'reg';fs=min(10*scale,(w-11)/fm.stringWidth(v,font,1))
                    line(x+5,y+h*.32,v,font,fs,'#FFFFFF' if not i else ink);x+=w
            y-=12*scale
        elif kind=='eq':
            for s in ls:
                s=s[2:];h=24*scale;y-=h;rect(49,y,514,h,pale);rect(49,y,3,h,teal)
                fs=min(12*scale,488/fm.stringWidth(s,'math',1))
                line(61,y+.32*h,s,'math',fs,ink)
            y-=11*scale
        else:
            for s in ls:
                if s.startswith('!'):
                    file=root/s[1:];w,h=Image.open(file).size;factor=min(514/w,488*scale/h)
                    y-=h*factor;c.drawImage(str(file),(612-w*factor)/2,y,w*factor,h*factor);y-=9
                elif s.startswith('## '):
                    y=par(s[3:],49,y-2,514,'head',14*scale,teal)-9*scale
                elif s.startswith('Caption: '):
                    y=par(s[9:],49,y,514,'reg',9.6*scale,gray)-13*scale
                elif s.startswith('https://'):
                    line(49,y-4,s,'reg',9.5*scale,teal);c.linkURL(s,(49,y-10,540,y+7),relative=1);y-=26*scale
                else:y=par(s,49,y,514,'body',12.1*scale)-11*scale
    return y
for i,page in enumerate(pages,1):
    title=page[0];c.bookmarkPage(str(i));c.addOutlineEntry(title,str(i))
    rect(49,808,24,4,teal);line(82,806,'TURBOGENCONTROL     /     TG200', 'head',9,teal)
    line(563,806,'BENZETİM ÇALIŞMASI     /     TÜRKÇE BASKI' if tr else 'SIMULATION STUDY     /     REVIEW 02','head',9,gray,True)
    line(49,769,title,'head',min(24,514/fm.stringWidth(title,'head',1)))
    scale=1
    while True:
        ix=len(c._code);bottom=body(page,scale)
        if bottom>54:break
        del c._code[ix:];scale-=.025
        assert scale>.72,(title,bottom)
    rect(49,42,514,.6,'#BCD0D6');line(49,23,'TG200    /    Yakıt debisiyle mil hızı kontrolü' if tr else 'TG200    /    Fuel-to-speed control','reg',9,gray)
    line(563,23,f'{i:02d}     /     {len(pages)}','head',9,teal,True);c.showPage()
c.save()
def md(page,pre=''):
    out=['## '+page[0]]
    for typ,ls in groupby(page[1:],block):
        ls=list(ls)
        if typ=='table':out+=['\n'.join([ls[0],'|---'*ls[0].count('|')]+ls[1:])]
        elif typ=='eq':out+=['~~~text\n'+'\n'.join(s[2:] for s in ls)+'\n~~~']
        else:
            for s in ls:
                if s.startswith('!'):s='!['+page[0]+']('+pre+s[1:]+')'
                elif s.startswith('## '):s='#'+s
                elif s.startswith('Caption: '):s='*'+s[9:]+'*'
                elif s.startswith('https://'):s='<'+s+'>'
                out.append(s)
    return '\n\n'.join(out)
(root/('thesis/TEZ.md' if tr else 'thesis/THESIS.md')).write_text('\n\n'.join(md(p,'../') for p in pages),encoding='utf-8')
intro=['# '+pages[0][0],pages[0][1][3:],'[Thesis PDF](thesis/TurboGenControl.pdf) · [Full text](thesis/THESIS.md) · [Reproduction guide](REPRODUCE.md) · [Second review](reviews/round-2.md) · [Corrections](reviews/resolution.md) · [MPC requirements, verification and safety analyses](assurance/README.md)']
intro+=['\n\n'.join(pages[1][1:4]),'![TG200 recovery](figures/recovery.png)',pages[0][-1][9:]]
for page in pages:
    if page[0].startswith(('7   ','8.2 ','11.3 ','12   ')):intro.append(md(page))
intro+=['## Data and code','[Mission](mission30/) · [Plant and component source](TG200/) · [Controller code and traces](controllers200/) · [All 54 comparisons](controllers200/six_cases.csv) · [Stress scores](controllers200/stress_results.csv) · [References](thesis/TurboGenControl.pdf#page=28)','This page is generated from the thesis source by tools/publish.py.']
if tr:
    intro=['# '+pages[0][0],pages[0][1][3:],
        '[Tez (PDF)](thesis/TurboGenControl-TR.pdf) · [Tam metin](thesis/TEZ.md) · [Terim tercihleri](thesis/TERIMLER.md) · [English](README.en.md) · [MPC gereksinimleri, doğrulama ve emniyet analizleri (İngilizce)](assurance/README.md)',
        '\n\n'.join(pages[1][1:4]),'![Hızlı ivmelenme sırasında mil hızı ve izleme hatası](figures/tr/recovery.png)',pages[0][-1][9:]]
    for p in pages:
        if p[0].startswith(('7   ','8   ','8.2 ','11.3 ','12   ')):intro.append(md(p))
    intro+=['## Veriler ve kaynak kodu',
        '[Görev profili](mission30/) · [Sistem modeli](TG200/) · [Kontrolörler ve benzetim kayıtları](controllers200/) · [54 deneyin sonuçları](controllers200/six_cases.csv) · [Zorlama deneyi](controllers200/stress_results.csv)',
        '## Deneylerin yinelenmesi ve inceleme kayıtları',
        '[Yineleme kılavuzu](REPRODUCE.md) · [İkinci teknik inceleme](reviews/round-2.md) · [Düzeltmeler](reviews/resolution.md) · [İngilizce tez](thesis/TurboGenControl.pdf)',
        'Bu sayfa Türkçe tez kaynağından üretilmiştir. Türkçe şekiller için `python tools/plots_tr.py`, tez ve bu sayfa için `python tools/publish.py --tr` komutlarını depo kök dizininde çalıştırın. Kod, veri sütunları ve önceki inceleme kayıtları özgün dilindedir.']
(root/('README.md' if tr else 'README.en.md')).write_text('\n\n'.join(intro)+'\n',encoding='utf-8')
