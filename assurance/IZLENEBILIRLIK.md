# TG200 • Simulink bloklarına kadar izlenebilirlik

[Simulink MPC](../controllers200/TG200_MPC.slx) · [Blok deneyleri](block-tests.md) · [PDF raporu](TG200-Izlenebilirlik.pdf) · [Blok ve kanıt matrisi](model_trace.csv) · [Gereksinimler](trace.csv) · [Blok envanteri](model_views/blocks.tsv) · [Simulink modeli](../TG200/TG200_Refined.mdl)

### Uygulama

MPC, tek bir S-işlevi yerine TG200_MPC/MPC altında Simulink bloklarıyla kuruldu. Deney betiği bu alt sistemi TG200_Refined modeline bellekte yerleştirir. Aynı iki girişi kullanan yerel modelin çıkışları ölçülen debiyi temsil eden valf durumu, dört tanılama değeri ve geçerlilik işaretidir.

### Örnek iz   /   SYS-06 → HLR-06 → MPC-11 ve MPC-13 → BLK-06

T₄ sınırı 1.350 K’dir. N130 ve N131 ölçülen hıza bağlı yakıt üst sınırlarını üretir. N134–N136 izin verilen komutu seçer. Yanma odası (637) sıcaklığı s4 (662) üzerinden okunur. Zorlamada tepe 1.343,82 K’dir. TB-06 ara değerleri ve izdüşümü, TS-06 fiziksel modelin sıcaklık kaydını denetler.

### Kanıtın kapsamı

TM ve TH deneyleri önceki MATLAB hesaplarını da içerir. TB deneyleri yeni blokları doğrudan sınar. İlk sürümdeki on durumun yalnız ikisi MPC hesabında kullanıldığından BLK-02 bu iki etkin durumu tanımlar. Bağımsız fiziksel koruma, konum izleme ve hedef işlemci zamanlaması hâlâ açıktır.

### Kimlikler ve gezinme

N öneki TG200_MPC modelindeki Simulink blok kimliğini, yalın sayı deney için yüklenen TG200_Refined modelindeki kimliği gösterir. F ayrı komut alıcısı, O çevrim dışı işlem, X eksik fiziksel işlevdir. Kaynak ve deney sütunları bağlantı içerir. CSV matrisinde tam blok yolları bulunur.

### V6   /   Gürültünün son örneği

Önceki MATLAB uyarlayıcısı 40. saniyede son gürültü değerini kullanmadığı için T₄ farkı 0,822 K oldu. Yalnızca indis düzeltilerek yinelenen deneyde en büyük sıcaklık farkı 5 × 10⁻¹¹ K’nin altına indi. TB-03, gürültü tablosunu 32.001 noktada sınar.

### Sonuçların okunması

M kapalı çevrim, B MATLAB bileşeni, F çerçeve, D doğrudan blok, S alt sistem taraması ve E envanter kanıtıdır. 48 önceki gereksinime 12 yeni gereksinim eklendi. Geçti sonucu uygulanan model kontrolüyle sınırlıdır. Donanım testleri ve yapısal kapsam ölçümü bu sayılara dahil değildir.

## Sistem gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
SYS-01 | — | Başlangıç dengesi | N11 N12 792 | [build_native:17](../controllers200/build_native.m#L17) | [TS-01](system-tests.md) | [model 0,9](model.csv) | Geçti
SYS-02 | — | Tırmanışta hız izleme | 791 792 N1 | [six_run:66](../controllers200/six_run.m#L66) | [TS-02](system-tests.md) | [model 0](model.csv) | Geçti
SYS-03 | — | Zorlama çevriminde hız izleme | 791 792 N1 | [run_stress:52](../controllers200/run_stress.m#L52) | [TS-03](system-tests.md) | [model 9](model.csv) | Geçti
SYS-04 | — | Sekiz parametre değişimi | 618 N17 792 | [six_run:28](../controllers200/six_run.m#L28) | [TS-04](system-tests.md) | [model 1–8](model.csv) | Geçti
SYS-05 | — | Pompaj marjının alt sınırı | 638 660 666 | [run_stress:43](../controllers200/run_stress.m#L43) | [TS-05](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-06 | — | Yanma odası çıkış sıcaklığı | 637 662 | [run_stress:40](../controllers200/run_stress.m#L40) | [TS-06](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-07 | — | Valf aralığı ve debi değişim hızı | N147 N11 793 | [build_native:109](../controllers200/build_native.m#L109) | [TS-07](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-08 | — | İki sınırlayıcının etkinliği | N130 N131 1024 | [stress_report:8](../controllers200/stress_report.m#L8) | [TS-08](system-tests.md) | [model 9](model.csv) | Geçti
SYS-09 | — | Elektrik yükünün karşılanması | 763 797 800 804 | [run_stress:49](../controllers200/run_stress.m#L49) | [TS-09](system-tests.md) | [model 0,9](model.csv) | Geçti
SYS-10 | — | Komut yetkisinin verilmesi | F | [mpc_frame:29](../controllers200/mpc_frame.m#L29) | [TS-10](system-tests.md) | [frames TS-10](frames.csv) | Geçti
SYS-11 | — | Geçersiz komut ve koruma isteği | N191 1025 F | [mpc_frame:45](../controllers200/mpc_frame.m#L45) | [TS-11](system-tests.md) | [frames TS-11](frames.csv) | Geçti
SYS-12 | — | Kilitli korumadan çıkış | F | [mpc_frame:48](../controllers200/mpc_frame.m#L48) | [TS-12](system-tests.md) | [frames TS-12](frames.csv) | Geçti
SYS-13 | — | Bağımsız fiziksel koruma | X | — | [TS-13](system-tests.md) | — | Açık
SYS-14 | — | Çerçeve ve tanılama kaydı | 1024 1025 740 | [run_stress:51](../controllers200/run_stress.m#L51) | [TS-14](system-tests.md) | [model 9](model.csv) | Kısmi
SYS-15 | — | Valf konum uyuşmazlığı | X | — | [TS-15](system-tests.md) | — | Açık

## Üst düzey yazılım gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
HLR-01 | SYS-01, 10 | Durumların ilk değerleri ve izin | N11 N12 F | [build_native:17](../controllers200/build_native.m#L17) | [TH-01](software-tests.md) | [components TM-01](components.csv) | Kısmi
HLR-02 | SYS-10, 11 | Giriş sağlığı, sıra ve zaman | F | [mpc_frame:9](../controllers200/mpc_frame.m#L9) | [TH-02](software-tests.md) | [frames TH-02](frames.csv) | Geçti
HLR-03 | SYS-10, 05, 06 | Kalibrasyon ve çalışma aralığı | N7 F | [mpc_frame:14](../controllers200/mpc_frame.m#L14) | [TH-03](software-tests.md) | [frames TH-03](frames.csv) | Geçti
HLR-04 | SYS-02, 03, 04, 09 | Denge debisi ve kazanç sıralama | N26 N36 N42 | [build_native:43](../controllers200/build_native.m#L43) | [TH-04](software-tests.md) | [components TM-02 TM-03 TM-04](components.csv) | Geçti
HLR-05 | SYS-02, 03, 04 | Tek düzeltmeli eniyileme | N5 N6 F | [build_native:89](../controllers200/build_native.m#L89) | [TH-05](software-tests.md) | [frames TH-05](frames.csv) | Geçti
HLR-06 | SYS-05, 06, 07, 08 | İzin verilen yakıt aralığı | N134 N135 N136 | [build_native:101](../controllers200/build_native.m#L101) | [TH-06](software-tests.md) | [components TM-13](components.csv) | Geçti
HLR-07 | SYS-07, 04 | Valf dinamiği ve hız sınırı | N146 N147 | [build_native:108](../controllers200/build_native.m#L108) | [TH-07](software-tests.md) | [components TM-14](components.csv) | Geçti
HLR-08 | SYS-02, 03, 08 | İntegral yığılmasının önlenmesi | N157 N164 | [build_native:114](../controllers200/build_native.m#L114) | [TH-08](software-tests.md) | [components TM-15 TM-16](components.csv) | Geçti
HLR-09 | SYS-11 | Hesap hatasında işlemi reddetme | N191 N197 F | [build_native:135](../controllers200/build_native.m#L135) | [TH-09](software-tests.md) | [frames TH-09](frames.csv) | Geçti
HLR-10 | SYS-11, 14 | Hedef işlemcide zamanlama | X | — | [TH-10](software-tests.md) | — | Açık
HLR-11 | SYS-11, 12 | İlk arıza ve sıfırlama sırası | F | [mpc_frame:45](../controllers200/mpc_frame.m#L45) | [TH-11](software-tests.md) | [frames TH-11](frames.csv) | Geçti
HLR-12 | SYS-14, 08 | Tanılama ve ihlal bayrakları | N198 O | [stress_report:8](../controllers200/stress_report.m#L8) | [TH-12](software-tests.md) | [components TM-17 TM-19](components.csv) | Kısmi
HLR-13 | SYS-13, 11 | Bağımsız koruma girişine öncelik | F | [mpc_frame:25](../controllers200/mpc_frame.m#L25) | [TH-13](software-tests.md) | [frames TH-13](frames.csv) | Geçti
HLR-14 | SYS-15, 11 | Konum hatasının süre denetimi | X | — | [TH-14](software-tests.md) | — | Açık

## Ayrıntılı MPC gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
MPC-01 | HLR-01 | Yakıt ve integral başlangıç değerleri | N11 N12 | [build_native:17](../controllers200/build_native.m#L17) | [TM-01](mpc-tests.md) | [components TM-01](components.csv) | Geçti
MPC-02 | HLR-04 | Anlık yükün ara değer hesabı | N16 N18 N29 | [build_native:25](../controllers200/build_native.m#L25) | [TM-02](mpc-tests.md) | [components TM-02](components.csv) | Geçti
MPC-03 | HLR-04 | İkinci dereceden denge modeli | N31 N34 N36 | [build_native:41](../controllers200/build_native.m#L41) | [TM-03](mpc-tests.md) | [components TM-03](components.csv) | Geçti
MPC-04 | HLR-04 | Hıza göre yerel model seçimi | N20 N41 N42 | [build_native:48](../controllers200/build_native.m#L48) | [TM-04](mpc-tests.md) | [components TM-04](components.csv) | Geçti
MPC-05 | HLR-05, 07 | Öngörü ufku ve valf gecikmesi | N49 N51 N54 | [build_native:53](../controllers200/build_native.m#L53) | [TM-05](mpc-tests.md) | [components TM-05](components.csv) | Geçti
MPC-06 | HLR-05 | Öngörü çekirdekleri | N58 N59 | [build_native:60](../controllers200/build_native.m#L60) | [TM-06](mpc-tests.md) | [components TM-06](components.csv) | Geçti
MPC-07 | HLR-05, 09 | Tekilliklerde süreklilik | N77 N96 | [build_native:70](../controllers200/build_native.m#L70) | [TM-07](mpc-tests.md) | [components TM-07](components.csv) | Geçti
MPC-08 | HLR-05 | Serbest yanıt ve duyarlılık | N110 N115 | [build_native:82](../controllers200/build_native.m#L82) | [TM-08](mpc-tests.md) | [components TM-08](components.csv) | Geçti
MPC-09 | HLR-05 | Yakıt düzeltmesinin hesabı | N119 N120 N121 | [build_native:89](../controllers200/build_native.m#L89) | [TM-09](mpc-tests.md) | [components TM-09](components.csv) | Geçti
MPC-10 | HLR-03, 06 | Tırmanıştaki sabit üst sınırlar | N130 N131 O | [calibrate200:38](../controllers200/calibrate200.m#L38) | [TM-10](mpc-tests.md) | [components TM-10](components.csv) | Geçti
MPC-11 | HLR-06 | Hıza bağlı üst sınırlar | N130 N131 | [build_native:98](../controllers200/build_native.m#L98) | [TM-11](mpc-tests.md) | [components TM-11](components.csv) | Geçti
MPC-12 | HLR-03, 09 | Tablo ve hız aralığı denetimi | N128 N129 N183 | [build_native:96](../controllers200/build_native.m#L96) | [TM-12](mpc-tests.md) | [components TM-12](components.csv) | Geçti
MPC-13 | HLR-06, 09 | Uygun aralığa izdüşüm | N134 N136 N137 | [build_native:103](../controllers200/build_native.m#L103) | [TM-13](mpc-tests.md) | [components TM-13](components.csv) | Geçti
MPC-14 | HLR-07 | Valf debisinin türevi | N147 N11 | [build_native:109](../controllers200/build_native.m#L109) | [TM-14](mpc-tests.md) | [components TM-14](components.csv) | Geçti
MPC-15 | HLR-08 | Tırmanışta geri hesaplama | N156 N157 | [build_native:115](../controllers200/build_native.m#L115) | [TM-15](mpc-tests.md) | [components TM-15](components.csv) | Geçti
MPC-16 | HLR-08 | Zorlamada koşullu integral | N160 N164 | [build_native:120](../controllers200/build_native.m#L120) | [TM-16](mpc-tests.md) | [components TM-16](components.csv) | Geçti
MPC-17 | HLR-12 | Etkin sınırın belirlenmesi | O | [stress_report:8](../controllers200/stress_report.m#L8) | [TM-17](mpc-tests.md) | [components TM-17](components.csv) | Geçti
MPC-18 | HLR-09 | Geçersiz aritmetik işlemler | N185 N190 N191 | [build_native:130](../controllers200/build_native.m#L130) | [TM-18](mpc-tests.md) | [components TM-18](components.csv) | Geçti
MPC-19 | HLR-12 | İhlal sayısı ve süresi | O | [stress_report:10](../controllers200/stress_report.m#L10) | [TM-19](mpc-tests.md) | [components TM-19](components.csv) | Geçti

## Simulink bloklarına özgü gereksinimler

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
BLK-01 | HLR-04, 05 | Yerel blok mimarisi | N1 | [build_native:7](../controllers200/build_native.m#L7) | [TB-01](block-tests.md) | [model_views/blocks native](model_views/blocks.tsv) | Geçti
BLK-02 | HLR-01 | İki etkin sürekli durum | N11 N12 | [build_native:17](../controllers200/build_native.m#L17) | [TB-02](block-tests.md) | [native_tests trim](native_tests.csv) | Geçti
BLK-03 | HLR-04 | Yük ve hız ara değerleri | N17 N18 N19 N26 N36 | [build_native:25](../controllers200/build_native.m#L25) | [TB-03](block-tests.md) | [native_boundaries Schedule / Noise](native_boundaries.csv) | Geçti
BLK-04 | HLR-05, 09 | Tekillik çevresinde geçiş | N64 N83 N96 | [build_native:70](../controllers200/build_native.m#L70) | [TB-04](block-tests.md) | [native_boundaries Horizon](native_boundaries.csv) | Geçti
BLK-05 | HLR-05 | Eğrilik ve ham istek | N119 N121 | [build_native:89](../controllers200/build_native.m#L89) | [TB-05](block-tests.md) | [native_tests trim / accelerate / decelerate](native_tests.csv) | Geçti
BLK-06 | HLR-06 | Yakıt aralığı ve eşitlik | N130 N131 N136 | [build_native:98](../controllers200/build_native.m#L98) | [TB-06](block-tests.md) | [native_boundaries Projection](native_boundaries.csv) | Geçti
BLK-07 | HLR-07 | Valf hız sınırının iki yönü | N146 N147 N149 | [build_native:109](../controllers200/build_native.m#L109) | [TB-07](block-tests.md) | [native_boundaries Valve](native_boundaries.csv) | Geçti
BLK-08 | HLR-08 | İntegralin dondurulma koşulu | N160 N164 N168 | [build_native:120](../controllers200/build_native.m#L120) | [TB-08](block-tests.md) | [native_boundaries Windup](native_boundaries.csv) | Geçti
BLK-09 | HLR-03 | Parametre ön denetimi | N7 O | [block_params:11](../controllers200/block_params.m#L11) | [TB-09](block-tests.md) | [native_tests preflight](native_tests.csv) | Geçti
BLK-10 | HLR-09 | Geçersiz girişin reddi | N128 N183 N191 | [build_native:96](../controllers200/build_native.m#L96) | [TB-10](block-tests.md) | [native_tests invalid / endpoints](native_tests.csv) | Geçti
BLK-11 | HLR-09, 12 | Komut ve türev izinleri | N194 N195 N197 | [build_native:143](../controllers200/build_native.m#L143) | [TB-11](block-tests.md) | [native_tests all](native_tests.csv) | Geçti
BLK-12 | HLR-04, 06, 07 | Kapalı çevrim eşdeğerliği | 824 1025 N1 | [install_native:11](../controllers200/install_native.m#L11) | [TB-12](block-tests.md) | [model 0–9](model.csv) | Geçti

## Raporun yeniden üretilmesi

MATLAB R2018b ve T-MATS kurulumundan sonra depo kökünde `addpath assurance` ve `capture_model` komutlarını çalıştırın. Ardından `python -X utf8 assurance/publish_trace.py` ile raporları oluşturun. Elle incelenmiş [eşleme listesi](model_map.txt) bu sürüme özgüdür. Model yerleşimi veya kaynak değişirse satırları, SID değerlerini ve PDF işaretlerinin konumlarını yeniden denetleyin.

## Simulink model görüntüleri

[MATLAB dışa aktarma betiği](capture_model.m) şemaları bellekte açar. Mod 1 bağlantısı ve algılayıcı kayıtları gösterilmiştir. Model dosyası değiştirilmemiştir. Görüntüler Simulink’in kendi şema çıktılarıdır. [Tırmanış bağlantısı](../controllers200/six_run.m#L18) · [Zorlama bağlantısı](../controllers200/run_stress.m#L18)

### Şekil 1 · TG200 kapalı çevrimi

`TG200_Refined`

**SYS-02–04   /   HLR-04–08** — Sarı MPC bloğu 824 numaralı alt sistemdir. Hız referansı ile 618 numaralı algılayıcının çıkışı buraya gelir. Mil hızı 792, komut 791 üzerinden izlenebilir.

**SYS-07–08   /   BLK-11** — Valf durumu Fuel limits (762) bloğuna gider. Caps (1024) ham istek, pompaj ve sıcaklık üst sınırları ile seçilen komutu kaydeder. Valid MPC (1025) geçerlilik işaretini kaydeder.

**Model sınırı** — Diskteki TG200_Refined.mdl değiştirilmedi. install_native.m, mod 1 benzetiminde önceki kontrolörü çıkarıp yeni alt sistemi bağlar. Diğer kontrol türleri kendi yollarını kullanır.

![TG200 kapalı çevrimi](model_views/loop.png)

### Şekil 2 · Elektrik yükünün doğrulanması

`TG200_Refined/Averaged generator`

**SYS-09   /   TS-09** — Soldaki 795 numaralı hız girişi ve 796 numaralı yük komutu, 797 numaralı makine ve dönüştürücü modeline gider. Electrical W (800) teslim edilen gücü, Command W (802) istenen gücü gösterir.

**Kanıt   /   EP_signals** — Component diagnostics (804) üzerinden alınan EP_signals dizisinin 2. sütunu yük komutuyla karşılaştırılır. Mutlak fark 200 W’tan küçük, 25, 26 ve 31. sütunlar geçerli olmalıdır. Kontrol doğrudan deney betiğinde yapılır. HIL deneyi açıktır.

![Elektrik yükünün doğrulanması](model_views/generator.png)

### Şekil 3 · Pompaj marjı ve yanma odası sıcaklığı

`TG200_Refined/IterativeSolver and InnerLoopPlant/InnerLoopPlant/Engine`

**SYS-05   /   TS-05** — Compressor (638) ve giriş istasyonu verileri, düzeltilmiş hız ve debiye göre nominal eğriyle karşılaştırılır. Zorlamada en düşük marj %15,495’tir. Alternatif eğri aynı kayıtta %2,859 verir. Fiziksel pompaj sınırı ölçülmelidir.

**SYS-06   /   TS-06** — Wf (634) yakıt girişinden Burner (637) bloğuna giden hattı izleyin. T₄, türbin öncesinde yanma odası çıkışından alınır. Shaft (652) ve jeneratör yükü (779) mil dinamiğine katılır.

![Pompaj marjı ve yanma odası sıcaklığı](model_views/engine.png)

### Şekil 4 · Ölçümden deney kaydına

`TG200_Refined/Outputs`

**SYS-05   /   660 ve 666** — Üstteki PlantOut veri yolundan s2 (660) ile C_Data (666) ayrılır. Giriş sıcaklığı, basıncı ve debisi ile kompresör basınç oranı ve düzeltilmiş hız kullanılır. Marj deney betiğinde yeniden hesaplanır.

**SYS-06   /   662** — s4 satırındaki kayıt bloğu SID 662’dir. TS-06 her örneği değerlendirir. MPC-19 eşik ihlallerini çevrim dışında sayar. Sınırda eşitlik ihlal sayılmaz.

**SYS-14   /   HLR-12** — İstasyon kayıtları ile Caps verisi ayrı kanallardan gelir. Tüm tanılama alanlarını sıra numarasıyla birleştiren bir donanım kaydı gösterilmediğinden iki gereksinim de kısmi durumdadır.

![Ölçümden deney kaydına](model_views/outputs.png)

### Şekil 5 · Kontrolörün işaret akışı

`TG200_MPC/MPC`

**SYS-01–08 · BLK-01–02** — Sol üstte girişler ve çalışma noktası, ortada öngörü ile eniyileme, sağda yakıt sınırları yer alır. Metered ve Integral iki sürekli durumdur.

**Bloklar ve doğrulama** — N11 ve N12 valf debisi ile integral düzeltmesini taşır. N194 ve N195 geçersiz işlemde iki türevi de sıfırlar. N197 geçersiz komutu NaN ile işaretler.

![Kontrolörün işaret akışı](model_views/MPC.png)

### Şekil 6 · Denge debisi ve kazanç sıralama

`TG200_MPC/MPC/Schedule`

**HLR-04 · MPC-02–04 · TB-03** — Clock, yük ve gürültü tablolarını sürer. N19 ölçülen hıza gürültüyü ekler. N20 izleme hatasını hesaplar.

**Bloklar ve doğrulama** — N34 altı terimi bir araya getirir. N36 denge debisini, N41 ve N42 yerel model katsayılarını verir. Tırmanışta 81, zorlamada 12.001 zaman noktası denetlendi.

![Denge debisi ve kazanç sıralama](model_views/Schedule.png)

### Şekil 7 · On adımlı öngörü

`TG200_MPC/MPC/Horizon`

**HLR-05 · MPC-05–07 · TB-04** — N49 zaman vektörü 5 ms ile 50 ms arasındaki on anı tanımlar. N51 üstel büyümeyi üretir.

**Bloklar ve doğrulama** — N58 ve N59 katsayıları vektör olarak hesaplar. Valfin fiziksel gecikmesi iki katına çıktığında dahi öngörüde 30 ms kullanılır.

![On adımlı öngörü](model_views/Horizon.png)

### Şekil 8 · L katsayısının sürekli uzantısı

`TG200_MPC/MPC/Horizon/Kernel L`

**MPC-06–07 · TB-04** — N64, mutlak değeri 0,001 değerinden küçük hız katsayıları için seri açılımını seçer. Sıfırda sonuç doğrudan h olur.

**Bloklar ve doğrulama** — N74 serisi 1 + x/2 + x²/6 biçimindedir. N66 etkin olmayan bölümde sıfıra bölmeyi önler. N77 iki yolu birleştirir.

![L katsayısının sürekli uzantısı](model_views/Kernel_L.png)

### Şekil 9 · Valf gecikmesi katsayısı

`TG200_MPC/MPC/Horizon/Kernel B`

**MPC-06–07 · TB-04** — Bu alt sistemde hız katsayısına valf zaman sabitinin tersi eklenir. Toplam sıfıra yaklaşırken iki üstel terimin farkı duyarlılık kaybına yol açabilir.

**Bloklar ve doğrulama** — N94 limit çarpanını h exp(−h/τ) olarak verir. N96 seri ile normal bölme arasında seçim yapar. Bağımsız sayısal integralle karşılaştırıldı.

![Valf gecikmesi katsayısı](model_views/Kernel_B.png)

### Şekil 10 · Yakıt düzeltmesinin hesabı

`TG200_MPC/MPC/Optimizer`

**MPC-08–09 · TB-05** — N110 duyarlılık vektörünü, N115 serbest yanıtı oluşturur. N116 iki vektörün iç çarpımını alır.

**Bloklar ve doğrulama** — N119 duyarlılık enerjisine 10⁶ ekler. N120 düzeltmeyi hesaplar. N121 düzeltmeyi denge debisi ve integral toplamından çıkarır.

![Yakıt düzeltmesinin hesabı](model_views/Optimizer.png)

### Şekil 11 · Pompaj ve sıcaklık sınırları

`TG200_MPC/MPC/Protection`

**MPC-10–13 · TB-06, TB-10** — N128 geçersiz tablo indisini önler. N130 ve N131 iki üst sınırı ayrı ayrı hesaplar. Ham hız ayrıca doğrulanır.

**Bloklar ve doğrulama** — N134 en düşük üst sınırı, N135 ve N136 izin verilen komutu bulur. N137 boş aralığı algılar. Her profil için 455 sınır deneyi uygulandı.

![Pompaj ve sıcaklık sınırları](model_views/Protection.png)

### Şekil 12 · Valf gecikmesi ve debi değişim hızı

`TG200_MPC/MPC/Valve`

**MPC-14 · TB-07** — N146 komut ile valf durumu farkını fiziksel zaman sabitine böler. N147 türevi iki yönde sınırlar.

**Bloklar ve doğrulama** — N149 gerçekleştirilemeyen yakıt düzeltmesini hesaplar. 30 ve 60 ms koşullarında yedişer giriş düzeyi sınandı.

![Valf gecikmesi ve debi değişim hızı](model_views/Valve.png)

### Şekil 13 · İntegral yığılmasının önlenmesi

`TG200_MPC/MPC/Bias`

**MPC-15–16 · TB-08** — Tırmanışta N157 geri hesaplama yapar. Zorlamada N160 ölü bölgeyi ve N163 işaretleri denetler.

**Bloklar ve doğrulama** — N164 yalnızca doyumu artıran integrali dondurur. N168 profile göre türevi seçer. Sıfır ve eşik değerleri dahil 21 birleşim denetlendi.

![İntegral yığılmasının önlenmesi](model_views/Bias.png)

### Şekil 14 · Geçerlilik ve komutun reddi

`TG200_MPC/MPC/Validity`

**HLR-09 · MPC-18 · TB-09–11** — N183 çalışma aralığını, N185 eğriliği ve N190 sayısal değerleri denetler. N191 tüm izin koşullarını birleştirir.

**Bloklar ve doğrulama** — Geçersiz işlemde komut kullanılamaz ve durumlar tutulur. Çerçeve sırası, kilitli arıza ve sıfırlama ayrı MATLAB alıcısında sınandı. Bu blok fiziksel kesme vanasını sürmez.

![Geçerlilik ve komutun reddi](model_views/Validity.png)
