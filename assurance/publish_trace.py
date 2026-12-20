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
assert len(trace)==len(mapping)==60
status={'PASS':'Geçti','OPEN':'Açık','PARTIAL':'Kısmi','FAIL':'Başarısız'}
url='https://github.com/volkanaranengineering/TurboGenControl/blob/main/'
titles={'SYS':'Sistem gereksinimleri','HLR':'Üst düzey yazılım gereksinimleri','MPC':'Ayrıntılı MPC gereksinimleri','BLK':'Simulink bloklarına özgü gereksinimler'}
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
    procedure={'TS':'system','TH':'software','TM':'mpc','TB':'block'}[test[:2]]+'-tests.md'
    if ev=='components' and test.startswith('TH'):
        keys={'TH-01':['TM-01'],'TH-04':['TM-02','TM-03','TM-04'],'TH-06':['TM-13'],'TH-07':['TM-14'],'TH-08':['TM-15','TM-16'],'TH-12':['TM-17','TM-19']}[test]
    else:keys=[test]
    assert any(s.startswith(test+' |') for s in (base/procedure).read_text(encoding='utf-8-sig').splitlines())
    if ev in ('components','frames'):
        assert set(keys)<={x['test'] for x in read(ev+'.csv')}
    if ev=='model':
        keys={'TS-01':['0,9'],'TS-02':['0'],'TS-03':['9'],'TS-04':['1–8'],'TS-08':['9'],'TS-09':['0,9'],'TS-14':['9']}.get(test,['0–9'])
    proof=ev+'.csv' if ev!='-' else ''
    if ev=='inventory':proof='model_views/blocks.tsv';keys=['native']
    if ev.startswith('native_'):keys=[{'TB-02':'trim','TB-03':'Schedule / Noise','TB-04':'Horizon','TB-05':'trim / accelerate / decelerate','TB-06':'Projection','TB-07':'Valve','TB-08':'Windup','TB-09':'preflight','TB-10':'invalid / endpoints','TB-11':'all'}[test]]
    index.append([rid,r['Parents'],label,targets,' / '.join(names),code,test,procedure,proof,' '.join(keys) if proof else '',r['Model result'],r['Scope']])
with (base/'model_trace.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['ID','Parents','Function_TR','SID_or_scope','Block_paths_or_scope','Source','Test','Procedure','Evidence','Case_or_check','Status','Evidence_scope','Additional_block_checks'])
    supplement={r['ID']:r['Additional_block_checks'] for r in read('supplemental.csv')}
    for row in index:w.writerow(row+[supplement.get(row[0],'')])
head='TG200 • Simulink bloklarına kadar izlenebilirlik'
intro=[
('Uygulama','MPC, tek bir S-işlevi yerine TG200_MPC/MPC altında Simulink bloklarıyla kuruldu. Deney betiği bu alt sistemi TG200_Refined modeline bellekte yerleştirir. Aynı iki girişi kullanan yerel modelin çıkışları ölçülen debiyi temsil eden valf durumu, dört tanılama değeri ve geçerlilik işaretidir.'),
('Örnek iz   /   SYS-06 → HLR-06 → MPC-11 ve MPC-13 → BLK-06','T₄ sınırı 1.350 K’dir. N130 ve N131 ölçülen hıza bağlı yakıt üst sınırlarını üretir. N134–N136 izin verilen komutu seçer. Yanma odası (637) sıcaklığı s4 (662) üzerinden okunur. Zorlamada tepe 1.343,82 K’dir. TB-06 ara değerleri ve izdüşümü, TS-06 fiziksel modelin sıcaklık kaydını denetler.'),
('Kanıtın kapsamı','TM ve TH deneyleri önceki MATLAB hesaplarını da içerir. TB deneyleri yeni blokları doğrudan sınar. İlk sürümdeki on durumun yalnız ikisi MPC hesabında kullanıldığından BLK-02 bu iki etkin durumu tanımlar. Bağımsız fiziksel koruma, konum izleme ve hedef işlemci zamanlaması hâlâ açıktır.'),
('Kimlikler ve gezinme','N öneki TG200_MPC modelindeki Simulink blok kimliğini, yalın sayı deney için yüklenen TG200_Refined modelindeki kimliği gösterir. F ayrı komut alıcısı, O çevrim dışı işlem, X eksik fiziksel işlevdir. Kaynak ve deney sütunları bağlantı içerir. CSV matrisinde tam blok yolları bulunur.'),
('V6   /   Gürültünün son örneği','Önceki MATLAB uyarlayıcısı 40. saniyede son gürültü değerini kullanmadığı için T₄ farkı 0,822 K oldu. Yalnızca indis düzeltilerek yinelenen deneyde en büyük sıcaklık farkı 5 × 10⁻¹¹ K’nin altına indi. TB-03, gürültü tablosunu 32.001 noktada sınar.'),
('Sonuçların okunması','M kapalı çevrim, B MATLAB bileşeni, F çerçeve, D doğrudan blok, S alt sistem taraması ve E envanter kanıtıdır. 48 önceki gereksinime 12 yeni gereksinim eklendi. Geçti sonucu uygulanan model kontrolüyle sınırlıdır. Donanım testleri ve yapısal kapsam ölçümü bu sayılara dahil değildir.')]
figs=[
('loop','TG200 kapalı çevrimi','TG200_Refined',[
('SYS-02–04   /   HLR-04–08','Sarı MPC bloğu 824 numaralı alt sistemdir. Hız referansı ile 618 numaralı algılayıcının çıkışı buraya gelir. Mil hızı 792, komut 791 üzerinden izlenebilir.'),
('SYS-07–08   /   BLK-11','Valf durumu Fuel limits (762) bloğuna gider. Caps (1024) ham istek, pompaj ve sıcaklık üst sınırları ile seçilen komutu kaydeder. Valid MPC (1025) geçerlilik işaretini kaydeder.'),
('Model sınırı','Diskteki TG200_Refined.mdl değiştirilmedi. install_native.m, mod 1 benzetiminde önceki kontrolörü çıkarıp yeni alt sistemi bağlar. Diğer kontrol türleri kendi yollarını kullanır.')]),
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
native=[
('MPC','Kontrolörün işaret akışı','SYS-01–08 · BLK-01–02','Sol üstte girişler ve çalışma noktası, ortada öngörü ile eniyileme, sağda yakıt sınırları yer alır. Metered ve Integral iki sürekli durumdur.','N11 ve N12 valf debisi ile integral düzeltmesini taşır. N194 ve N195 geçersiz işlemde iki türevi de sıfırlar. N197 geçersiz komutu NaN ile işaretler.'),
('Schedule','Denge debisi ve kazanç sıralama','HLR-04 · MPC-02–04 · TB-03','Clock, yük ve gürültü tablolarını sürer. N19 ölçülen hıza gürültüyü ekler. N20 izleme hatasını hesaplar.','N34 altı terimi bir araya getirir. N36 denge debisini, N41 ve N42 yerel model katsayılarını verir. Tırmanışta 81, zorlamada 12.001 zaman noktası denetlendi.'),
('Horizon','On adımlı öngörü','HLR-05 · MPC-05–07 · TB-04','N49 zaman vektörü 5 ms ile 50 ms arasındaki on anı tanımlar. N51 üstel büyümeyi üretir.','N58 ve N59 katsayıları vektör olarak hesaplar. Valfin fiziksel gecikmesi iki katına çıktığında dahi öngörüde 30 ms kullanılır.'),
('Kernel_L','L katsayısının sürekli uzantısı','MPC-06–07 · TB-04','N64, mutlak değeri 0,001 değerinden küçük hız katsayıları için seri açılımını seçer. Sıfırda sonuç doğrudan h olur.','N74 serisi 1 + x/2 + x²/6 biçimindedir. N66 etkin olmayan bölümde sıfıra bölmeyi önler. N77 iki yolu birleştirir.'),
('Kernel_B','Valf gecikmesi katsayısı','MPC-06–07 · TB-04','Bu alt sistemde hız katsayısına valf zaman sabitinin tersi eklenir. Toplam sıfıra yaklaşırken iki üstel terimin farkı duyarlılık kaybına yol açabilir.','N94 limit çarpanını h exp(−h/τ) olarak verir. N96 seri ile normal bölme arasında seçim yapar. Bağımsız sayısal integralle karşılaştırıldı.'),
('Optimizer','Yakıt düzeltmesinin hesabı','MPC-08–09 · TB-05','N110 duyarlılık vektörünü, N115 serbest yanıtı oluşturur. N116 iki vektörün iç çarpımını alır.','N119 duyarlılık enerjisine 10⁶ ekler. N120 düzeltmeyi hesaplar. N121 düzeltmeyi denge debisi ve integral toplamından çıkarır.'),
('Protection','Pompaj ve sıcaklık sınırları','MPC-10–13 · TB-06, TB-10','N128 geçersiz tablo indisini önler. N130 ve N131 iki üst sınırı ayrı ayrı hesaplar. Ham hız ayrıca doğrulanır.','N134 en düşük üst sınırı, N135 ve N136 izin verilen komutu bulur. N137 boş aralığı algılar. Her profil için 455 sınır deneyi uygulandı.'),
('Valve','Valf gecikmesi ve debi değişim hızı','MPC-14 · TB-07','N146 komut ile valf durumu farkını fiziksel zaman sabitine böler. N147 türevi iki yönde sınırlar.','N149 gerçekleştirilemeyen yakıt düzeltmesini hesaplar. 30 ve 60 ms koşullarında yedişer giriş düzeyi sınandı.'),
('Bias','İntegral yığılmasının önlenmesi','MPC-15–16 · TB-08','Tırmanışta N157 geri hesaplama yapar. Zorlamada N160 ölü bölgeyi ve N163 işaretleri denetler.','N164 yalnızca doyumu artıran integrali dondurur. N168 profile göre türevi seçer. Sıfır ve eşik değerleri dahil 21 birleşim denetlendi.'),
('Validity','Geçerlilik ve komutun reddi','HLR-09 · MPC-18 · TB-09–11','N183 çalışma aralığını, N185 eğriliği ve N190 sayısal değerleri denetler. N191 tüm izin koşullarını birleştirir.','Geçersiz işlemde komut kullanılamaz ve durumlar tutulur. Çerçeve sırası, kilitli arıza ve sıfırlama ayrı MATLAB alıcısında sınandı. Bu blok fiziksel kesme vanasını sürmez.')]
for name,title,ids,a,b in native:
    path='TG200_MPC/MPC'
    if name!='MPC':path+='/'+('Horizon/' if name.startswith('Kernel') else '')+name.replace('_',' ')
    figs.append((name,title,path,[(ids,a),('Bloklar ve doğrulama',b)]))
md=['# '+head,'[Simulink MPC](../controllers200/TG200_MPC.slx) · [Blok deneyleri](block-tests.md) · [PDF raporu](TG200-Izlenebilirlik.pdf) · [Blok ve kanıt matrisi](model_trace.csv) · [Gereksinimler](trace.csv) · [Blok envanteri](model_views/blocks.tsv) · [Simulink modeli](../TG200/TG200_Refined.mdl)']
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
md+=['## Simulink model görüntüleri','[MATLAB dışa aktarma betiği](capture_model.m) şemaları bellekte açar. Mod 1 bağlantısı ve algılayıcı kayıtları gösterilmiştir. Model dosyası değiştirilmemiştir. Görüntüler Simulink’in kendi şema çıktılarıdır. [Tırmanış bağlantısı](../controllers200/six_run.m#L18) · [Zorlama bağlantısı](../controllers200/run_stress.m#L18)']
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
    rect(0,0,W,7,teal);text(44,40,'TG200    /    MPC     •     İZLENEBİLİRLİK RAPORU                                      SÜRÜM  3     /     SLX',12,teal,'B')
    text(44,85,title,30,ink,'B');text(45,114,sub,14,muted)
    rect(44,793,W-88,1,'#BCD0D6')
    text(44,818,'TurboGenControl     /     Model ve yazılım doğrulaması',11,muted)
    text(1085,818,f'{n:02d}    /    19',12,teal,'B')
    pdf.bookmarkPage(str(n));pdf.addOutlineEntry(title,str(n))
start(1,head,'Gereksinim  →  Simulink bloğu veya MATLAB işlevi  →  deney  →  kayıtlı sonuç')
from collections import Counter
totals=Counter(r['Model result'] for r in trace)
assert not totals['FAIL'], 'Include failures in the publication summary before release'
for j,(num,label) in enumerate([(str(len(trace)),'Gereksinim'),(str(totals['PASS']),'Model kontrolünü geçti'),(str(totals['PARTIAL']),'Kısmi kanıt'),(str(totals['OPEN']),'Açık')]):
    x=44+277*j;rect(x,140,267,69,'#E8F4F2');text(x+13,185,num,26,teal,'B');text(x+65,182,label,14,ink,'B')
y=247
for title,body in intro:
    text(45,y,title,17,teal,'B');y=para(45,y+24,body,W-104,14)+19
assert y<809,y
pdf.showPage()
for page,(group,title) in enumerate(titles.items(),2):
    start(page,title,'Kaynak adları ve deney kodları tıklanabilir. SID numaralarının blok karşılıkları son bölümde gösterilmiştir.')
    x=[52,145,318,617,732,920,997,1090]
    rect(44,139,W-88,32,ink)
    for xx,t in zip(x,['Kimlik','Üst gereksinimler','İşlev','SID / kapsam','Kaynak · satır','Deney','Kanıt','Sonuç']):text(xx,160,t,11,white,'B')
    y=171
    for i,(rid,parent,label,target,_,src,test,procedure,proof,key,state,scope) in enumerate(index):
        if not rid.startswith(group):continue
        if i%2==0:rect(44,y,W-88,30,'#EFF5F8')
        vals=[rid,short(parent),label,target,mapping[rid][2],test,{'model.csv':'M','components.csv':'B','frames.csv':'F','native_tests.csv':'D','native_boundaries.csv':'S','model_views/blocks.tsv':'E','':'—'}[proof],status[state]]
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
    text(45,y+27,'Kanıt     M  model.csv       B  components.csv       F  frames.csv       D  blok       S  tarama       E  envanter',12,muted)
    text(45,y+49,'Kapsam     F  ayrı alıcı       O  çevrim dışı işlem       X  modelde bulunmayan işlev',12,muted)
    pdf.showPage()
for page,(stem,title,path,pars) in enumerate(figs,6):
    start(page,'Şekil '+str(page-5)+'   /   '+title,path)
    file=views/(stem+'.png')
    w,h=Image.open(file).size
    scale=min(742/w,602/h)
    pdf.drawImage(str(file),40+(742-w*scale)/2,H-450-h*scale/2,w*scale,h*scale)
    # Coordinates relative to the native R2018b diagram bounds, measured from top left.
    pins={
     'loop':[(.22,.11,174,149,'824   /   HLR-05'),(.08,.18,48,327,'618   /   HLR-04'),(.19,.30,310,373,'Caps   /   SYS-08'),(.484,.968,330,739,'791   /   İstek'),(.612,.968,490,739,'792   /   SYS-02')],
     'generator':[(.51,.03,330,234,'797   /   SYS-09'),(.52,.89,267,665,'804   /   TS-09')],
     'engine':[(.33,.42,262,540,'638   /   SYS-05'),(.47,.086,387,192,'637   /   SYS-06'),(.23,.54,125,627,'652   /   Mil')],
     'outputs':[(.76,.076,595,194,'660   /   s2'),(.76,.174,595,263,'662   /   s4'),(.76,.371,595,371,'666   /   C_Data')]}
    for fx,fy,lx,ly,lab in pins.get(stem,[]):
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
    if stem in [v[0] for v in native]:
        prefix=path+'/'
        direct=[b for b in blocks.values() if b['block'].startswith(prefix) and '/' not in b['block'][len(prefix):] and b['type'] not in ['Inport','Outport']]
        y+=10
        text(825,y,'Blok kimlikleri',14,teal,'B')
        y=para(825,y+25,'  •  '.join(b['SID']+' '+b['block'].split('/')[-1] for b in direct),311,11)
        assert y<759,y
    text(44,774,'Simulink R2018b    /    Simulink şemasının dışa aktarımı    /    '+stem+'.png',11,muted)
    pdf.showPage()
pdf.save()
