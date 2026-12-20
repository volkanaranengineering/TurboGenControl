"""Build the Turkish trace report from the reviewed mapping and recorded tests."""
from pathlib import Path
import csv
from PIL import Image
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import simpleSplit
from reportlab.lib.pagesizes import landscape,A3
base=Path(__file__).resolve().parent
views=base/'model_views'
def read(p,sep=','):
    with (base/p).open(encoding='utf-8-sig') as f:
        return list(csv.DictReader(f,delimiter=sep))
trace=read('trace.csv')
blocks={b['SID']:b for b in read('model_views/blocks.tsv','\t')}
mapping=dict((r[0],r[1:]) for r in csv.reader((base/'model_map.txt').read_text(encoding='utf-8-sig').splitlines(),delimiter='|'))
assert len(trace)==len(mapping)==48
status={'PASS':'Geçti','OPEN':'Açık','PARTIAL':'Kısmi','FAIL':'Başarısız'}
url='https://github.com/volkanaranengineering/TurboGenControl/blob/62ffc0d9bbcb4c7efce930b9a9cc3fd4184d69bf/'
titles={'SYS':'Sistem gereksinimleri','HLR':'Üst düzey yazılım gereksinimleri','MPC':'Ayrıntılı MPC gereksinimleri'}
extra={'F':'Ayrı MATLAB çerçeve alıcısı','O':'Çevrim dışı hesap','X':'Modelde işlev yok'}
def link(text,target):
    return f'[{text}]({target})'
index=[]
for k,r in enumerate(trace,2):
    rid=r['ID'];label,targets,src,ev=mapping[rid]
    names=[blocks[t]['block'] if t in blocks else extra[t] for t in targets.split()]
    code=''
    if src!='-':
        file,num=src.split(':')
        assert int(num)<=len((base.parent/'controllers200'/f'{file}.m').read_text(encoding='utf-8-sig').splitlines())
        assert (base.parent/'controllers200'/f'{file}.m').read_text(encoding='utf-8-sig').splitlines()[int(num)-1].strip() not in ('end','')
        code=f'../controllers200/{file}.m#L{num}'
    test=r['Test']
    procedure={'TS':'system','TH':'software','TM':'mpc'}[test[:2]]+'-tests.md'
    if ev=='components' and test.startswith('TH'):
        keys={'TH-01':['TM-01'],'TH-04':['TM-02','TM-03','TM-04'],'TH-06':['TM-13'],'TH-07':['TM-14'],'TH-08':['TM-15','TM-16'],'TH-12':['TM-17','TM-19']}[test]
    else:keys=[test]
    assert any(s.startswith(test+' |') for s in (base/procedure).read_text(encoding='utf-8-sig').splitlines())
    if ev in ('components','frames'):
        assert set(keys)<={x['test'] for x in read(ev+'.csv')}
    if ev=='model':
        keys={'TS-01':['0,9'],'TS-02':['0'],'TS-03':['9'],'TS-04':['1–8'],'TS-08':['9'],'TS-09':['0,9'],'TS-14':['9']}.get(test,['0–9'])
    proof=ev+'.csv' if ev!='-' else ''
    index.append([rid,r['Parents'],label,targets,' / '.join(names),code,test,procedure,proof,' '.join(keys) if proof else '',r['Model result'],r['Scope']])
with (base/'model_trace.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['ID','Parents','Function_TR','SID_or_scope','Block_paths_or_scope','Source','Test','Procedure','Evidence','Case_or_check','Status','Evidence_scope'])
    w.writerows(index)
head='TG200 • Gereksinimden modele izlenebilirlik'
intro=[
('Kapsam ve karar','İkinci sürümdeki 48 gereksinimin 41’i incelenen model kontrollerini geçti. Üçü için kanıt kısmi, dördü için doğrulama açık. Bu rapor 62ffc0d sürümündeki kayıtları ve gerçek TG200_Refined modelinin bloklarını eşler. Yeni bir benzetim veya donanım deneyi yapılmadı.'),
('Örnek iz   /   SYS-06 → HLR-06 → MPC-11 ve MPC-13','T₄ için üst sınır 1.350 K’dir. 823 numaralı blokta ölçülen hıza göre iki yakıt üst sınırı hesaplanır ve istek izin verilen aralığa çekilir. 637 numaralı yanma odasının çıkışı, 662 numaralı kayıt bloğunda s4 olarak saklanır. TS-06 kapsamında s4.Tt değeri 1,8’e bölünerek kelvine çevrilir. Zorlama deneyinde en yüksek değer 1.343,82 K, üst sınıra kalan fark 6,18 K’dir.'),
('Arıza örneği   /   SYS-11 → HLR-09 → MPC-18','Geçersiz aritmetik sonuçta ortak MPC işlevi komut üretimini reddeder. Sürekli zamanlı blok benzetimi durdurur. Ayrı MATLAB alıcısı ise koruma isteğini kilitler. TM-18 aritmetik denetimi, TH-09 komutun reddini, TS-11 benzetilmiş saatle tepkiyi sınar. Hedef işlemcideki zamanlama HLR-10 kapsamında açıktır.'),
('Tabloların okunması','SID, TG200_Refined içindeki Simulink blok kimliğidir. F ayrı çerçeve alıcısını, O çevrim dışı hesabı, X karşılığı bulunmayan işlevi gösterir. Bir satırdaki bloklar uygulamayı veya ölçüm noktasını belirtir. Üst gereksinimler aynı düzey önekiyle kısaltılmıştır. Kaynak bağlantısı ilgili kod satırına gider.'),
('Kanıtın sınırı','Deney kodu planlanan prosedürü, kanıt sütunu kaydedilmiş kapsamı gösterir. M model.csv içindeki koşul numarasıdır. 0 nominal tırmanış, 1–8 parametre değişimleri, 9 zorlama deneyidir. B bileşen kontrollerini, F çerçeve deneylerini gösterir. Kısmi sonuçlar bütünleşik başlatma ve tanılama kayıtlarıyla ilgilidir. Açık işlevler bağımsız koruma, valf konumu ve hedef zamanlamasıdır.')]
figs=[
('loop','Mil hızı çevrimi ve yakıt komutu','TG200_Refined',[
('SYS-02–04   /   HLR-04–08','Sol üstteki sarı blok SID 823’tür. N_request referansı ve 618 numaralı algılayıcının süzdüğü hız bu bloğa girer. TG_request (791) ve TG_speed (792) izleme hatası hesabında kullanılan büyüklükleri gösterir. Deney betiği referansı komut düğümlerinden yeniden hesaplar.'),
('MPC-02–16   /   SYS-07–08','Diskteki adı Simple PI controller, kayıtlı işlevi fuel_sfun_400’dür. Tırmanış betiği six_speed, zorlama betiği görseldeki stress_speed işlevini bağlar. Her ikisi de mod 1’de mpc_sample üzerinden mpc_law işlevini çağırır.'),
('Tanılama ve debi','Turkuaz Caps, yalnız zorlama düzeninde eklenen geçici kayıt bloğudur. Ham istek, iki üst sınır ve seçilen komutu kaydeder. Fuel limits (762) sabit valf aralığını uygular. Değişken üst sınırlar 823 içinde hesaplanır. TG_fuel (793) valf debisini kaydeder.')]),
('generator','Elektrik yükünün doğrulanması','TG200_Refined/Averaged generator',[
('SYS-09   /   TS-09','Soldaki 795 numaralı hız girişi ve 796 numaralı yük komutu, 797 numaralı makine ve dönüştürücü modeline gider. Electrical W (800) teslim edilen gücü, Command W (802) istenen gücü gösterir.'),
('Kanıt   /   EP_signals','Component diagnostics (804) üzerinden alınan EP_signals dizisinin 2. sütunu yük komutuyla karşılaştırılır. Mutlak fark 200 W’tan küçük, 25, 26 ve 31. sütunlar geçerli olmalıdır. Kontrol doğrudan deney betiğinde yapılır. HIL deneyi açıktır.')]),
('engine','Pompaj marjı ve yanma odası sıcaklığı','TG200_Refined/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine',[
('SYS-05   /   TS-05','Compressor (638) ve giriş istasyonu verileri, düzeltilmiş hız ve debiye göre nominal eğriyle karşılaştırılır. Zorlamada en düşük marj %15,495’tir. Alternatif eğri aynı kayıtta %2,859 verir. Fiziksel pompaj sınırı ölçülmelidir.'),
('SYS-06   /   TS-06','Wf (634) yakıt girişinden Burner (637) bloğuna giden hattı izleyin. T₄, türbin öncesinde yanma odası çıkışından alınır. Shaft (652) ve jeneratör yükü (779) mil dinamiğine katılır.')]),
('outputs','Ölçümden deney kaydına','TG200_Refined/Outputs',[
('SYS-05   /   660 ve 666','Üstteki PlantOut veri yolundan s2 (660) ile C_Data (666) ayrılır. Giriş sıcaklığı, basıncı ve debisi ile kompresör basınç oranı ve düzeltilmiş hız kullanılır. Marj deney betiğinde yeniden hesaplanır.'),
('SYS-06   /   662','s4 satırındaki kayıt bloğu SID 662’dir. TS-06 her örneği değerlendirir. MPC-19 eşik ihlallerini çevrim dışında sayar. Sınırda eşitlik ihlal sayılmaz.'),
('SYS-14   /   HLR-12','İstasyon kayıtları ile Caps verisi ayrı kanallardan gelir. Tüm tanılama alanlarını sıra numarasıyla birleştiren bir donanım kaydı gösterilmediğinden iki gereksinim de kısmi durumdadır.')])]
md=['# '+head,'[PDF raporu](TG200-Izlenebilirlik.pdf) · [Blok ve kanıt matrisi](model_trace.csv) · [Gereksinimler](trace.csv) · [Blok envanteri](model_views/blocks.tsv) · [Simulink modeli](../TG200/TG200_Refined.mdl)']
for title,body in intro:md+=['### '+title,body]
def short(s):
    if s=='System need':return '—'
    return s[:4]+', '.join(x[4:] for x in s.split())
for group,title in titles.items():
    md+=['## '+title,'Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç\n---|---|---|---|---|---|---|---']
    for i,(rid,parent,label,target,_,src,test,procedure,proof,key,state,scope) in enumerate(index):
        if not rid.startswith(group):continue
        ref=mapping[rid][2]
        md[-1]+='\n'+' | '.join([rid,short(parent),label,target,link(ref,src) if src else '—',link(test,procedure),link(proof[:-4]+' '+key,proof) if proof else '—',status[state]])
md+=['## Raporun yeniden üretilmesi','MATLAB R2018b ve T-MATS kurulumundan sonra depo kökünde `addpath assurance` ve `capture_model` komutlarını çalıştırın. Ardından `python -X utf8 assurance/publish_trace.py` ile raporları oluşturun. Elle incelenmiş [eşleme listesi](model_map.txt) bu sürüme özgüdür. Model yerleşimi veya kaynak değişirse satırları, SID değerlerini ve PDF işaretlerinin konumlarını yeniden denetleyin.']
md+=['## Simulink model görüntüleri','[MATLAB dışa aktarma betiği](capture_model.m) şemaları bellekte açar. Zorlama deneyindeki işlev bağlantısı ve Caps kaydı gösterilmiş, iki blok renkle vurgulanmıştır. Model dosyası değiştirilmemiştir. Görüntüler Simulink’in kendi şema çıktılarıdır. [Tırmanış bağlantısı](../controllers200/six_run.m#L13) · [Zorlama bağlantısı](../controllers200/run_stress.m#L13)']
for n,(stem,title,path,pars) in enumerate(figs,1):
    md+=['### Şekil '+str(n)+' · '+title,'`'+path+'`']
    for a,b in pars:md+=['**'+a+'** — '+b]
    md+=['!['+title+'](model_views/'+stem+'.png)']
(base/'IZLENEBILIRLIK.md').write_text('\n\n'.join(md)+'\n',encoding='utf-8')
W,H=landscape(A3)
for code,name in [('R','segoeui'),('B','segoeuib')]:
    pdfmetrics.registerFont(TTFont(code,'C:/Windows/Fonts/'+name+'.ttf'))
pdf=Canvas(str(base/'TG200-Izlenebilirlik.pdf'),pagesize=(W,H))
pdf.setTitle(head)
ink='#122F46';teal='#00786F';muted='#466175';white='#FFFFFF'
def rect(x,y,w,h,c):
    pdf.setFillColor(HexColor(c));pdf.rect(x,H-y-h,w,h,fill=1,stroke=0)
def text(x,y,s,size=13,c=ink,font='R',href=None):
    pdf.setFont(font,size);pdf.setFillColor(HexColor(c));pdf.drawString(x,H-y,s)
    width=pdfmetrics.stringWidth(s,font,size)
    assert x+width<W-18,(s,width)
    if href:pdf.linkURL(href,(x,H-y-3,x+width,H-y+size))
def para(x,y,s,width,size=15):
    for line in simpleSplit(s,'R',size,width):
        text(x,y,line,size);y+=size*1.43
    return y
def start(n,title,sub):
    rect(0,0,W,7,teal);text(44,40,'TG200    /    MPC     •     İZLENEBİLİRLİK RAPORU                                      SÜRÜM  2     /     62ffc0d',12,teal,'B')
    text(44,85,title,30,ink,'B');text(45,114,sub,14,muted)
    rect(44,793,W-88,1,'#BCD0D6')
    text(44,818,'TurboGenControl     /     Model ve yazılım doğrulaması',11,muted)
    text(1085,818,f'{n:02d}    /    08',12,teal,'B')
    pdf.bookmarkPage(str(n));pdf.addOutlineEntry(title,str(n))
start(1,head,'Gereksinim  →  Simulink bloğu veya MATLAB işlevi  →  deney  →  kayıtlı sonuç')
for j,(num,label) in enumerate([('48','Gereksinim'),('41','Model kontrolünü geçti'),('3','Kısmi kanıt'),('4','Açık')]):
    x=44+277*j;rect(x,140,267,69,'#E8F4F2');text(x+13,185,num,26,teal,'B');text(x+65,182,label,14,ink,'B')
y=247
for title,body in intro:
    text(45,y,title,17,teal,'B');y=para(45,y+24,body,W-104,14)+19
assert y<809,y
pdf.showPage()
for page,(group,title) in enumerate(titles.items(),2):
    start(page,title,'Kaynak adları ve deney kodları tıklanabilir. SID numaralarının blok karşılıkları son dört sayfada gösterilmiştir.')
    x=[52,145,318,617,732,920,997,1090]
    rect(44,139,W-88,32,ink)
    for xx,t in zip(x,['Kimlik','Üst gereksinimler','İşlev','SID / kapsam','Kaynak · satır','Deney','Kanıt','Sonuç']):text(xx,160,t,11,white,'B')
    y=171
    for i,(rid,parent,label,target,_,src,test,procedure,proof,key,state,scope) in enumerate(index):
        if not rid.startswith(group):continue
        if i%2==0:rect(44,y,W-88,30,'#EFF5F8')
        vals=[rid,short(parent),label,target,mapping[rid][2],test,{'model.csv':'M','components.csv':'B','frames.csv':'F','':'—'}[proof],status[state]]
        for col,(xx,val) in enumerate(zip(x,vals)):
            href=None
            if col==4 and src:href=url+src[3:]
            if col==5:href=url+'assurance/'+procedure
            if col==6 and proof:href=url+'assurance/'+proof
            color=teal if href or col==7 else ink
            if col==7 and state!='PASS':color='#A14B00'
            font='B' if col in (0,7) else 'R'
            sz=12
            while pdfmetrics.stringWidth(val,font,sz)>(x+[1157])[col+1]-xx-7:sz-=.25
            assert sz>=9,(rid,val)
            text(xx,y+20,val,sz,color,font,href)
        y+=30
    text(45,y+27,'Kanıt     M  model.csv       B  components.csv       F  frames.csv       —  uygulanabilir yürütme kaydı yok',12,muted)
    text(45,y+49,'Kapsam     F  ayrı alıcı       O  çevrim dışı işlem       X  modelde bulunmayan işlev',12,muted)
    pdf.showPage()
for page,(stem,title,path,pars) in enumerate(figs,5):
    start(page,'Şekil '+str(page-4)+'   /   '+title,path)
    file=views/(stem+'.png')
    w,h=Image.open(file).size
    scale=min(742/w,602/h)
    pdf.drawImage(str(file),40+(742-w*scale)/2,H-450-h*scale/2,w*scale,h*scale)
    # Coordinates relative to the native R2018b diagram bounds, measured from top left.
    pins={
     'loop':[(.22,.11,174,149,'823   /   HLR-05'),(.08,.18,48,327,'618   /   HLR-04'),(.334,.19,321,327,'Caps   /   SYS-08'),(.484,.968,330,739,'791   /   İstek'),(.612,.968,490,739,'792   /   SYS-02')],
     'generator':[(.51,.03,330,234,'797   /   SYS-09'),(.52,.89,267,665,'804   /   TS-09')],
     'engine':[(.33,.42,262,540,'638   /   SYS-05'),(.47,.086,387,192,'637   /   SYS-06'),(.23,.54,125,627,'652   /   Mil')],
     'outputs':[(.76,.076,595,194,'660   /   s2'),(.76,.174,595,263,'662   /   s4'),(.76,.371,595,371,'666   /   C_Data')]}
    for fx,fy,lx,ly,lab in pins[stem]:
        px=40+(742-w*scale)/2+fx*w*scale;py=450-h*scale/2+fy*h*scale
        bw=pdfmetrics.stringWidth(lab,'B',11)+16
        pdf.setStrokeColor(HexColor(teal));pdf.setLineWidth(1.1)
        pdf.line(px,H-py,lx+bw/2,H-ly-10)
        pdf.setFillColor(HexColor(teal));pdf.circle(px,H-py,3,fill=1,stroke=0)
        rect(lx,ly,bw,21,teal);text(lx+8,ly+14,lab,11,white,'B')
    rect(800,157,2,585,'#D9E7E9')
    y=182
    for a,b in pars:
        text(825,y,a,15,teal,'B');y=para(825,y+26,b,312,14)+28
    assert y<784,y
    text(44,774,'Simulink R2018b    /    Bellekteki zorlama düzeni    •    Blok etiketleri rapora eklendi    /    '+stem+'.png',11,muted)
    pdf.showPage()
pdf.save()
