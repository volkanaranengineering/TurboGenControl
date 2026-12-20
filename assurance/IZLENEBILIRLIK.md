# TG200 • Gereksinimden modele izlenebilirlik

[PDF raporu](TG200-Izlenebilirlik.pdf) · [Blok ve kanıt matrisi](model_trace.csv) · [Gereksinimler](trace.csv) · [Blok envanteri](model_views/blocks.tsv) · [Simulink modeli](../TG200/TG200_Refined.mdl)

### Kapsam ve karar

İkinci sürümdeki 48 gereksinimin 41’i incelenen model kontrollerini geçti. Üçü için kanıt kısmi, dördü için doğrulama açık. Bu rapor 62ffc0d sürümündeki kayıtları ve gerçek TG200_Refined modelinin bloklarını eşler. Yeni bir benzetim veya donanım deneyi yapılmadı.

### Örnek iz   /   SYS-06 → HLR-06 → MPC-11 ve MPC-13

T₄ için üst sınır 1.350 K’dir. 823 numaralı blokta ölçülen hıza göre iki yakıt üst sınırı hesaplanır ve istek izin verilen aralığa çekilir. 637 numaralı yanma odasının çıkışı, 662 numaralı kayıt bloğunda s4 olarak saklanır. TS-06 kapsamında s4.Tt değeri 1,8’e bölünerek kelvine çevrilir. Zorlama deneyinde en yüksek değer 1.343,82 K, üst sınıra kalan fark 6,18 K’dir.

### Arıza örneği   /   SYS-11 → HLR-09 → MPC-18

Geçersiz aritmetik sonuçta ortak MPC işlevi komut üretimini reddeder. Sürekli zamanlı blok benzetimi durdurur. Ayrı MATLAB alıcısı ise koruma isteğini kilitler. TM-18 aritmetik denetimi, TH-09 komutun reddini, TS-11 benzetilmiş saatle tepkiyi sınar. Hedef işlemcideki zamanlama HLR-10 kapsamında açıktır.

### Tabloların okunması

SID, TG200_Refined içindeki Simulink blok kimliğidir. F ayrı çerçeve alıcısını, O çevrim dışı hesabı, X karşılığı bulunmayan işlevi gösterir. Bir satırdaki bloklar uygulamayı veya ölçüm noktasını belirtir. Üst gereksinimler aynı düzey önekiyle kısaltılmıştır. Kaynak bağlantısı ilgili kod satırına gider.

### Kanıtın sınırı

Deney kodu planlanan prosedürü, kanıt sütunu kaydedilmiş kapsamı gösterir. M model.csv içindeki koşul numarasıdır. 0 nominal tırmanış, 1–8 parametre değişimleri, 9 zorlama deneyidir. B bileşen kontrollerini, F çerçeve deneylerini gösterir. Kısmi sonuçlar bütünleşik başlatma ve tanılama kayıtlarıyla ilgilidir. Açık işlevler bağımsız koruma, valf konumu ve hedef zamanlamasıdır.

## Sistem gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
SYS-01 | — | Başlangıç dengesi | 823 792 793 | [six_speed:9](../controllers200/six_speed.m#L9) | [TS-01](system-tests.md) | [model 0,9](model.csv) | Geçti
SYS-02 | — | Tırmanışta hız izleme | 791 792 823 | [six_run:56](../controllers200/six_run.m#L56) | [TS-02](system-tests.md) | [model 0](model.csv) | Geçti
SYS-03 | — | Zorlama çevriminde hız izleme | 791 792 823 | [run_stress:42](../controllers200/run_stress.m#L42) | [TS-03](system-tests.md) | [model 9](model.csv) | Geçti
SYS-04 | — | Sekiz parametre değişimi | 618 823 792 | [six_run:19](../controllers200/six_run.m#L19) | [TS-04](system-tests.md) | [model 1–8](model.csv) | Geçti
SYS-05 | — | Pompaj marjının alt sınırı | 638 660 666 | [run_stress:33](../controllers200/run_stress.m#L33) | [TS-05](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-06 | — | Yanma odası çıkış sıcaklığı | 637 662 | [run_stress:30](../controllers200/run_stress.m#L30) | [TS-06](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-07 | — | Valf aralığı ve debi değişim hızı | 823 762 793 | [mpc_law:50](../controllers200/mpc_law.m#L50) | [TS-07](system-tests.md) | [model 0–9](model.csv) | Geçti
SYS-08 | — | İki sınırlayıcının etkinliği | 823 | [stress_report:8](../controllers200/stress_report.m#L8) | [TS-08](system-tests.md) | [model 9](model.csv) | Geçti
SYS-09 | — | Elektrik yükünün karşılanması | 763 797 800 804 | [run_stress:39](../controllers200/run_stress.m#L39) | [TS-09](system-tests.md) | [model 0,9](model.csv) | Geçti
SYS-10 | — | Komut yetkisinin verilmesi | F | [mpc_frame:29](../controllers200/mpc_frame.m#L29) | [TS-10](system-tests.md) | [frames TS-10](frames.csv) | Geçti
SYS-11 | — | Geçersiz komut ve koruma isteği | F | [mpc_frame:45](../controllers200/mpc_frame.m#L45) | [TS-11](system-tests.md) | [frames TS-11](frames.csv) | Geçti
SYS-12 | — | Kilitli korumadan çıkış | F | [mpc_frame:48](../controllers200/mpc_frame.m#L48) | [TS-12](system-tests.md) | [frames TS-12](frames.csv) | Geçti
SYS-13 | — | Bağımsız fiziksel koruma | X | — | [TS-13](system-tests.md) | — | Açık
SYS-14 | — | Çerçeve ve tanılama kaydı | 823 740 | [run_stress:41](../controllers200/run_stress.m#L41) | [TS-14](system-tests.md) | [model 9](model.csv) | Kısmi
SYS-15 | — | Valf konum uyuşmazlığı | X | — | [TS-15](system-tests.md) | — | Açık

## Üst düzey yazılım gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
HLR-01 | SYS-01, 10 | Durumların ilk değerleri ve izin | 823 F | [six_speed:9](../controllers200/six_speed.m#L9) | [TH-01](software-tests.md) | [components TM-01](components.csv) | Kısmi
HLR-02 | SYS-10, 11 | Giriş sağlığı, sıra ve zaman | F | [mpc_frame:9](../controllers200/mpc_frame.m#L9) | [TH-02](software-tests.md) | [frames TH-02](frames.csv) | Geçti
HLR-03 | SYS-10, 05, 06 | Kalibrasyon ve çalışma aralığı | F | [mpc_frame:14](../controllers200/mpc_frame.m#L14) | [TH-03](software-tests.md) | [frames TH-03](frames.csv) | Geçti
HLR-04 | SYS-02, 03, 04, 09 | Denge debisi ve kazanç sıralama | 618 823 | [mpc_law:27](../controllers200/mpc_law.m#L27) | [TH-04](software-tests.md) | [components TM-02 TM-03 TM-04](components.csv) | Geçti
HLR-05 | SYS-02, 03, 04 | Tek düzeltmeli eniyileme | 823 F | [mpc_law:43](../controllers200/mpc_law.m#L43) | [TH-05](software-tests.md) | [frames TH-05](frames.csv) | Geçti
HLR-06 | SYS-05, 06, 07, 08 | İzin verilen yakıt aralığı | 823 | [mpc_law:25](../controllers200/mpc_law.m#L25) | [TH-06](software-tests.md) | [components TM-13](components.csv) | Geçti
HLR-07 | SYS-07, 04 | Valf dinamiği ve hız sınırı | 823 793 | [mpc_law:51](../controllers200/mpc_law.m#L51) | [TH-07](software-tests.md) | [components TM-14](components.csv) | Geçti
HLR-08 | SYS-02, 03, 08 | İntegral yığılmasının önlenmesi | 823 | [mpc_law:54](../controllers200/mpc_law.m#L54) | [TH-08](software-tests.md) | [components TM-15 TM-16](components.csv) | Geçti
HLR-09 | SYS-11 | Hesap hatasında işlemi reddetme | 823 F | [mpc_law:45](../controllers200/mpc_law.m#L45) | [TH-09](software-tests.md) | [frames TH-09](frames.csv) | Geçti
HLR-10 | SYS-11, 14 | Hedef işlemcide zamanlama | X | — | [TH-10](software-tests.md) | — | Açık
HLR-11 | SYS-11, 12 | İlk arıza ve sıfırlama sırası | F | [mpc_frame:45](../controllers200/mpc_frame.m#L45) | [TH-11](software-tests.md) | [frames TH-11](frames.csv) | Geçti
HLR-12 | SYS-14, 08 | Tanılama ve ihlal bayrakları | 823 O | [stress_report:8](../controllers200/stress_report.m#L8) | [TH-12](software-tests.md) | [components TM-17 TM-19](components.csv) | Kısmi
HLR-13 | SYS-13, 11 | Bağımsız koruma girişine öncelik | F | [mpc_frame:25](../controllers200/mpc_frame.m#L25) | [TH-13](software-tests.md) | [frames TH-13](frames.csv) | Geçti
HLR-14 | SYS-15, 11 | Konum hatasının süre denetimi | X | — | [TH-14](software-tests.md) | — | Açık

## Ayrıntılı MPC gereksinimleri

Gereksinim | Üst düzey | İşlev | SID / kapsam | Kaynak | Deney | Kanıt | Sonuç
---|---|---|---|---|---|---|---
MPC-01 | HLR-01 | On durumun ilk değerleri | 823 | [stress_speed:9](../controllers200/stress_speed.m#L9) | [TM-01](mpc-tests.md) | [components TM-01](components.csv) | Geçti
MPC-02 | HLR-04 | Anlık yükün ara değer hesabı | 823 | [mpc_sample:3](../controllers200/mpc_sample.m#L3) | [TM-02](mpc-tests.md) | [components TM-02](components.csv) | Geçti
MPC-03 | HLR-04 | İkinci dereceden denge modeli | 823 | [mpc_law:27](../controllers200/mpc_law.m#L27) | [TM-03](mpc-tests.md) | [components TM-03](components.csv) | Geçti
MPC-04 | HLR-04 | Hıza göre yerel model seçimi | 618 823 | [mpc_law:29](../controllers200/mpc_law.m#L29) | [TM-04](mpc-tests.md) | [components TM-04](components.csv) | Geçti
MPC-05 | HLR-05, 07 | Öngörü ufku ve valf gecikmesi | 823 | [run_stress:17](../controllers200/run_stress.m#L17) | [TM-05](mpc-tests.md) | [components TM-05](components.csv) | Geçti
MPC-06 | HLR-05 | Öngörü çekirdekleri | 823 | [mpc_law:33](../controllers200/mpc_law.m#L33) | [TM-06](mpc-tests.md) | [components TM-06](components.csv) | Geçti
MPC-07 | HLR-05, 09 | Tekilliklerde süreklilik | 823 | [mpc_law:35](../controllers200/mpc_law.m#L35) | [TM-07](mpc-tests.md) | [components TM-07](components.csv) | Geçti
MPC-08 | HLR-05 | Serbest yanıt ve duyarlılık | 823 | [mpc_law:43](../controllers200/mpc_law.m#L43) | [TM-08](mpc-tests.md) | [components TM-08](components.csv) | Geçti
MPC-09 | HLR-05 | Yakıt düzeltmesinin hesabı | 823 | [mpc_law:46](../controllers200/mpc_law.m#L46) | [TM-09](mpc-tests.md) | [components TM-09](components.csv) | Geçti
MPC-10 | HLR-03, 06 | Tırmanıştaki sabit üst sınırlar | 823 O | [calibrate200:38](../controllers200/calibrate200.m#L38) | [TM-10](mpc-tests.md) | [components TM-10](components.csv) | Geçti
MPC-11 | HLR-06 | Hıza bağlı üst sınırlar | 823 | [mpc_law:19](../controllers200/mpc_law.m#L19) | [TM-11](mpc-tests.md) | [components TM-11](components.csv) | Geçti
MPC-12 | HLR-03, 09 | Tablo ve hız aralığı denetimi | 823 | [mpc_law:14](../controllers200/mpc_law.m#L14) | [TM-12](mpc-tests.md) | [components TM-12](components.csv) | Geçti
MPC-13 | HLR-06, 09 | Uygun aralığa izdüşüm | 823 | [mpc_law:50](../controllers200/mpc_law.m#L50) | [TM-13](mpc-tests.md) | [components TM-13](components.csv) | Geçti
MPC-14 | HLR-07 | Valf debisinin türevi | 823 793 | [mpc_law:51](../controllers200/mpc_law.m#L51) | [TM-14](mpc-tests.md) | [components TM-14](components.csv) | Geçti
MPC-15 | HLR-08 | Tırmanışta geri hesaplama | 823 | [mpc_law:59](../controllers200/mpc_law.m#L59) | [TM-15](mpc-tests.md) | [components TM-15](components.csv) | Geçti
MPC-16 | HLR-08 | Zorlamada koşullu integral | 823 | [mpc_law:57](../controllers200/mpc_law.m#L57) | [TM-16](mpc-tests.md) | [components TM-16](components.csv) | Geçti
MPC-17 | HLR-12 | Etkin sınırın belirlenmesi | O | [stress_report:8](../controllers200/stress_report.m#L8) | [TM-17](mpc-tests.md) | [components TM-17](components.csv) | Geçti
MPC-18 | HLR-09 | Geçersiz aritmetik işlemler | 823 | [mpc_law:47](../controllers200/mpc_law.m#L47) | [TM-18](mpc-tests.md) | [components TM-18](components.csv) | Geçti
MPC-19 | HLR-12 | İhlal sayısı ve süresi | O | [stress_report:10](../controllers200/stress_report.m#L10) | [TM-19](mpc-tests.md) | [components TM-19](components.csv) | Geçti

## Raporun yeniden üretilmesi

MATLAB R2018b ve T-MATS kurulumundan sonra depo kökünde `addpath assurance` ve `capture_model` komutlarını çalıştırın. Ardından `python -X utf8 assurance/publish_trace.py` ile raporları oluşturun. Elle incelenmiş [eşleme listesi](model_map.txt) bu sürüme özgüdür. Model yerleşimi veya kaynak değişirse satırları, SID değerlerini ve PDF işaretlerinin konumlarını yeniden denetleyin.

## Simulink model görüntüleri

[MATLAB dışa aktarma betiği](capture_model.m) şemaları bellekte açar. Zorlama deneyindeki işlev bağlantısı ve Caps kaydı gösterilmiş, iki blok renkle vurgulanmıştır. Model dosyası değiştirilmemiştir. Görüntüler Simulink’in kendi şema çıktılarıdır. [Tırmanış bağlantısı](../controllers200/six_run.m#L13) · [Zorlama bağlantısı](../controllers200/run_stress.m#L13)

### Şekil 1 · Mil hızı çevrimi ve yakıt komutu

`TG200_Refined`

**SYS-02–04   /   HLR-04–08** — Sol üstteki sarı blok SID 823’tür. N_request referansı ve 618 numaralı algılayıcının süzdüğü hız bu bloğa girer. TG_request (791) ve TG_speed (792) izleme hatası hesabında kullanılan büyüklükleri gösterir. Deney betiği referansı komut düğümlerinden yeniden hesaplar.

**MPC-02–16   /   SYS-07–08** — Diskteki adı Simple PI controller, kayıtlı işlevi fuel_sfun_400’dür. Tırmanış betiği six_speed, zorlama betiği görseldeki stress_speed işlevini bağlar. Her ikisi de mod 1’de mpc_sample üzerinden mpc_law işlevini çağırır.

**Tanılama ve debi** — Turkuaz Caps, yalnız zorlama düzeninde eklenen geçici kayıt bloğudur. Ham istek, iki üst sınır ve seçilen komutu kaydeder. Fuel limits (762) sabit valf aralığını uygular. Değişken üst sınırlar 823 içinde hesaplanır. TG_fuel (793) valf debisini kaydeder.

![Mil hızı çevrimi ve yakıt komutu](model_views/loop.png)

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
