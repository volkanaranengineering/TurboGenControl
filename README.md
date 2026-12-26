# TG200 türbojeneratöründe yakıt debisiyle mil hızı kontrolü

[**İzlenebilirlik raporu (PDF)**](assurance/TG200-Izlenebilirlik.pdf) · [Gereksinimlerden Simulink bloklarına](assurance/IZLENEBILIRLIK.md) · [Türkçe tez (PDF)](thesis/TurboGenControl-TR.pdf) · [Tezin tam metni](thesis/TEZ.md) · [Terimler](thesis/TERIMLER.md) · [Gereksinimler ve doğrulama](assurance/README.md) · [English](README.en.md)

**Yük artarken mil hızını ne kadar hızlı yükseltebiliriz?** 200 kW gücündeki TG200’ün 15 saniyelik zorlama çevriminde en büyük hız açığı, çevrimin başlamasından 1,5 saniye sonra 1.433,49 dev/dak’a ulaşıyor. 175 ms sonra yakıt debisini belirleyen kısıt değişir. Pompaj marjına bağlı üst sınırın yerini sıcaklığa bağlı üst sınır alır.

## Öğretici makale

[**TG200’de model öngörülü hız kontrolü · PDF**](thesis/TG200-Ogretici.pdf) · [Çevrim içi metin](thesis/OGRETICI.md) · [Örnek hesap](thesis/ornek.py)

**21 sayfalık Türkçe makale** milin güç dengesinden başlayıp on hız öngörüsünden tek bir yakıt komutunun nasıl elde edildiğini gösterir. 12 Simulink ekran görüntüsü, 20 denklem grubunu ilgili bloklarla birlikte incelemenizi sağlar. PDF’de görüntüye tıklayarak özgün boyutunu açabilirsiniz.

| Bölüm | İnceleme konusu | İlgili dosya |
|---|---|---|
| 1–5 | Mil dinamiği, 1,675 s anında etkin olan yakıt sınırı ve başarım ölçütleri | [Zorlama kaydı](controllers200/stress_MPC.csv) |
| 6–10 | Durum denklemleri, valf gecikmesi, öngörü integralleri ve tekilliklerin giderilmesi | [Simulink modeli](controllers200/TG200_MPC.slx) |
| 11–15 | En iyi düzeltme, yakıt sınırları, integral yığılması ve geçersiz komutun reddi | [Denklem ve blok dizini](thesis/denklem_izi.csv) |
| 16 | 41 blokta 140 sayısal değerin denetlenmesi | [MATLAB deneyi](thesis/denklem_deneyi.m) · [Sonuçlar](thesis/denklem_deneyi.csv) |
| 17–21 | Gereksinimlerin izlenmesi, hata enjeksiyonu, doğrulama ve geçerleme | [60 gereksinimin izlenebilirlik matrisi](assurance/model_trace.csv) |

### Bir denklemi modelde izleyin

Örneğin 11. bölümdeki D12 için [Optimizer görüntüsünü](assurance/model_views/Optimizer.png) açın. Correction (N120) bloğu G/Q değerini üretir. Request (N121) bu değeri denge debisi ile integral düzeltmesinin toplamından çıkarır. [Deney kaydında](thesis/denklem_deneyi.csv) N120 değeri −0,107600 lbm/s olduğu için ham komut 0,143154 lbm/s’ye yükselir. Sıcaklığa bağlı üst sınır seçilen komutu 0,048067 lbm/s’ye indirir.

Bu örneği MATLAB R2018b ve Simulink ile yinelemek için temiz bir oturumda depo kökünde aşağıdaki komutları çalıştırın.

~~~matlab
addpath(fullfile(pwd,'thesis'))
denklem_deneyi
~~~

Betik [SLX modeline](controllers200/TG200_MPC.slx) geçici ölçüm uçları ekler, sonuç CSV’sini yeniler ve modeli kaydetmeden kapatır. **140 karşılaştırmanın tamamı geçti.** Bu tek çalışma noktası deneyi, daha önce yapılan kapalı çevrim deneylerini tamamlar. MATLAB olmadan `python thesis/izle.py` ile kayıtlı karşılaştırmaları ve [57 denklem–gereksinim bağlantısını](thesis/denklem_izi.csv) denetleyebilirsiniz.

![TG200’de hız referansı ile mil hızının ilk üç saniyedeki değişimi](thesis/hiz.svg)

Depo kökünde `python thesis/ornek.py` komutunu çalıştırın. Python 3 dışında bir kurulum gerekmez. Betik, hata kareleri toplamının **%96,53’ünün 1–2 s aralığında** oluştuğunu gösterir ve yedi ölçütü [Simulink doğrulama sonuçlarıyla](assurance/model.csv) karşılaştırır. Yeni bir benzetim çalıştırmak için [model kılavuzunu](controllers200/NATIVE.md) izleyin.

### Terim seçimi

[Sinan Muter’in İTÜ tezindeki](https://polen.itu.edu.tr/entities/publication/a48f8bea-32d5-4431-8e11-d40da057ff3f) **model öngörülü kontrol** ve **kazanç sıralama**, [Çimen ve diğerlerinin makalesindeki](https://dergipark.org.tr/tr/download/article-file/1329659#page=5) **öngörü ufku**, [Ertuğrul, Erkan ve Üvet’in çalışmasındaki](https://dergipark.org.tr/tr/download/article-file/225411) **bozucu giriş gözlemcisi** ve **gürbüzlük** terimlerini kullanıyoruz. Yöntemi anlatırken “kontrol”, komutu üreten birim için “denetleyici” diyoruz. Kodla eşleştirmek için model öngörülü kontrolün İngilizce kısaltmasını (MPC) koruduk.

## 1. Altı denetleyicinin karşılaştırılması

[30 dakikalık görev profilinden](mission30/) tek bir tipik tırmanış kesiti seçildi. Görevin 218–258. saniyeleri arasında elektrik yükü 200 kW’tan 180 kW’a düşüp yeniden 200 kW’a çıkarken hız referansı yaklaşık 42.183 dev/dak’tan 42.423 dev/dak’a yükseldi. Tüm denetleyiciler aynı [TG200 modeli](TG200/) ve aynı komutlarla sınandı.

Her denetleyici için üç ayar denendi. Nominal sınırları sağlayan ayarlar arasından kök ortalama kare hatası (RMSE) en düşük olan seçildi. Ardından ayarlar sabit tutularak sekiz parametre değişimi ayrı ayrı uygulandı. Böylece altı nominal koşul ve 48 değişim deneyi olmak üzere **54 kapalı çevrim benzetimi** karşılaştırıldı. Seçilen altı nominal koşul, 18 ayar denemesinin de içinde yer alır.

Hız hatası, gerçek mil hızından referans hız çıkarılarak hesaplandı. Tepe hata, bu farkın en büyük mutlak değeridir. Çizelgedeki tüm hatalar dev/dak cinsindendir. Son iki sütun, sekiz değişim deneyinde her ölçüt için elde edilen en büyük değeri gösterir.

| Denetleyici | Nominal RMSE | Nominal tepe hata | En kötü RMSE | En büyük tepe hata |
|---|---:|---:|---:|---:|
| Hıza bağlı doğrusal MPC | **0,1299** | **0,3131** | 2,458 | 34,98 |
| İkinci dereceden uyarlamalı denetleyici | 0,1323 | 0,5443 | 37,816 | 64,84 |
| İkinci dereceden ileri besleme + PI + bozucu giriş gözlemcisi (DOB) | 0,1418 | 0,8102 | **2,252** | 35,29 |
| Hıza bağlı H∞ denetleyicisi | 0,1480 | 0,3865 | 3,566 | **31,03** |
| Doğrusal olmayan dinamik tersleme + genişletilmiş durum gözlemcisi (ESO) | 0,1403 | 0,7174 | 2,284 | 36,54 |
| Referans düzenleyicili PI | 0,1333 | 0,5398 | 3,006 | 39,92 |

![Altı denetleyicinin tırmanışta hız izleme ve parametre değişimlerine verdiği yanıtlar](figures/tr/six_comparison.png)

### Gürbüzlük deneyleri ne gösterdi?

Atalet momenti ±%20, yakıtın alt ısıl değeri ve yük kestirimi ayrı ayrı ±%5 değiştirildi. Diğer iki deneyde valf zaman sabiti 30 ms’den 60 ms’ye çıkarıldı ve hız ölçümüne etkin değeri 2 dev/dak olan gürültü eklendi.

- **Tüm kayıt boyunca** en kötü RMSE’yi ileri besleme + PI + DOB en aza indirdi. En büyük anlık sapmayı sınırlamada H∞ öne çıktı.
- **İlk iki saniye dışarıda bırakıldığında** MPC’nin sekiz deneydeki en yüksek RMSE’si 0,548 dev/dak oldu. Bu değer diğer beş denetleyicinin aynı ölçüte göre elde ettiği değerlerin altında kaldı. Bu fark, başlangıçtaki bozucu etkinin sıralamayı ne kadar değiştirdiğini gösteriyor.
- **Yavaş valfle** uyarlamalı denetleyicide salınım görüldü. İkinci ayar aynı koşulda RMSE’yi 37,816’dan 0,196 dev/dak’a düşürdü. Bu ayar diğer bütün değişimlerde yeniden sınanmadığı için ana karşılaştırmada ilk seçim korundu.

[Ayar denemeleri](controllers200/six_tuning.csv) · [54 deneyin verileri](controllers200/six_cases.csv) · [Özet ölçütler](controllers200/six_summary.csv) · [Valf gecikmesi deneyi](controllers200/lag_check.csv)

## 2. Pompaj ve sıcaklık sınırlarının devreye girdiği deney

[MPC, ileri besleme + PI + DOB ve H∞ denetleyicilerinin hız yanıtlarını ve aşım değerlerini karşılaştıran videoyu izleyin (MP4, 17 saniye).](videos/TG200.mp4)

Tipik tırmanışta yakıt üst sınırları devreye girmedi. Bu nedenle MPC, PI + DOB ve H∞ için 20.000 ft irtifada, standart atmosfer sıcaklığının 20 °C üzerinde, 15 saniyelik tek bir zorlama çevrimi oluşturuldu. Hız referansı 0,5 saniyede 43.000’den 45.000 dev/dak’a çıkarıldı. Yük 150 kW’tan önce 170, ardından 200 kW’a yükseltildi ve yeniden 150 kW’a indirildi.

| Denetleyici | RMSE (dev/dak) | En büyük hız açığı (dev/dak) | En büyük pozitif hata (dev/dak) | En düşük pompaj marjı | En yüksek T₄ (K) |
|---|---:|---:|---:|---:|---:|
| MPC | **252,44** | **1.433,49** | 180,87 | %15,495 | 1.343,82 |
| İleri besleme + PI + DOB | 253,76 | 1.438,09 | 180,53 | %15,493 | 1.343,82 |
| H∞ | 253,02 | 1.436,95 | **65,46** | %15,494 | 1.343,82 |

![Hızlı ivmelenme sonrasında üç denetleyicinin hız açığı ve toparlanma davranışı](figures/tr/recovery.png)

Üç denetleyici de ivmelenme sırasında benzer bir hız açığı verdi. Toparlanma sırasında H∞, referansın üzerindeki en büyük sapmayı MPC’ye göre yaklaşık %64 azalttı. MPC’de pompaj marjına bağlı yakıt sınırı toplam 0,6675 saniye, sıcaklığa bağlı sınır ise 0,7050 saniye etkin kaldı.

**Sınırlayıcının devreye girmesiyle işletme sınırının aşılması farklı olaylardır.** Nominal kompresör eğrisine göre üç denetleyicide de pompaj marjı %15’in altına düşmedi ve yanma odası çıkış sıcaklığı T₄, 1.350 K’yi aşmadı. Aynı MPC kaydı alternatif eğriyle değerlendirildiğinde en düşük marj %2,859 oldu ve marj 5,6375 saniye boyunca %15’in altında kaldı. Bu duyarlılık, gerçek pompaj sınırının ölçülmesi gerektiğini gösteriyor.

[Çevrim komutları](controllers200/stress_cycle.csv) · [Geçici rejim grafikleri](figures/tr/stress_comparison.png) · [Sınırlayıcıların etkinlik süreleri](controllers200/stress_events.csv) · [Deney sonuçları](controllers200/stress_results.csv)

## 3. MPC tasarımı ve gereksinimler

MPC, yük ve hız referansından ikinci dereceden bir bağıntıyla denge yakıt debisini hesaplar. Ölçülen mil hızına göre yerel doğrusal modeli günceller. Valf dinamiğini hesaba katarak 50 ms’lik öngörü ufkunda 5 ms aralıklarla on hız öngörüsü yapar. Ufuk boyunca sabit tutulan yakıt düzeltmesini, izleme hatası ile düzeltme büyüklüğünü birlikte en aza indirecek biçimde seçer.

İstenen debi, valfin çalışma aralığı ve iki yakıt üst sınırı dikkate alınarak sınırlandırılır. Tırmanışta sabit, zorlama deneyinde ise ölçülen hıza bağlı üst sınırlar kullanılır. Valfin gecikmesi ve debi değişim hızı sınırı bu işlemden sonra uygulanır. Bu nedenle komutun sınırlar içinde kalması, gerçek debinin ve gaz yolu değişkenlerinin her an sınırlar içinde kalacağını tek başına garanti etmez.

DO-178C yaklaşımıyla düzenlenen [izlenebilirlik matrisinde](assurance/trace.csv) her gereksinim için üst düzey bağlantı, uygunluk gösterim yöntemi (MoC), deney adımları, kabul ölçütü ve önceki ve güncel sürümün sonuçları bulunur. Kullanılan yöntemler teknik inceleme, analiz, kapalı çevrim benzetimi, birim testi, hata enjeksiyonu, zamanlama analizi ve donanım içeren çevrim testidir (HIL).

| Düzey | Kapsam | Gereksinim | Deney tanımları |
|---|---|---:|---|
| [Kontrol sistemi](assurance/system.md) | Hız izleme, yakıt, yük, sıcaklık, pompaj ve koruma | 15 | [TS](assurance/system-tests.md) |
| [Üst düzey yazılım gereksinimleri](assurance/software.md) | Giriş geçerliliği, hesaplama, arıza yönetimi ve yeniden devreye alma | 14 | [TH](assurance/software-tests.md) |
| [Ayrıntılı MPC gereksinimleri](assurance/mpc.md) | Öngörü denklemleri, sayısal kararlılık, yakıt seçimi ve integral yığılmasının önlenmesi | 19 | [TM](assurance/mpc-tests.md) |
| [Simulink blok gereksinimleri](assurance/block.md) | Durumlar, ara değer hesabı, öngörü, yakıt sınırları ve arıza durumunda çıkışlar | 12 | [TB](assurance/block-tests.md) |

Örneğin [SYS-03](assurance/system.md) zorlama çevriminde RMSE için 260 dev/dak, tepe hata için 1.500 dev/dak ve çevrim sonundaki mutlak hata için 1 dev/dak üst sınırı koyar. Ölçülen değerler sırasıyla 252,44, 1.433,49 ve 0,172 dev/dak’tır. Bu eşikler ilk sonuçlar görüldükten sonra sonraki sürümlerdeki başarım kaybını saptamak amacıyla belirlendi. Uçak düzeyinde onaylanmış kabul sınırları henüz belirlenmedi.

## 4. Hata türleri, etkileri ve kritiklik analizi (FMEA/FMECA)

[16 hata türünü kapsayan FMECA](assurance/fmeca.md), her hata türünün yerel etkisini, sistem sonucunu, algılanabilirliğini, önceliğini ve doğrulama deneyini ilişkilendirir. Arıza sıklığı ve bağımsız algılama kapsamı ölçülmediğinden öncelikler nitel olarak belirlendi.

| Hata türü | Olası sonuç | Alınan önlem veya kalan gereksinim |
|---|---|---|
| Hızın olduğundan düşük ölçülmesi | Fazla yakıt ve aşırı hız | Geçersiz veri reddedilir. Makul görünen sapmalar için bağımsız hız ölçümü gerekir. |
| Sayısal taşma veya tekillik | Hatalı debi komutu | Tekilliklerde limit değerleri kullanılır. Geçersiz hesap sonucu komuta dönüştürülmez. |
| Bozuk kalibrasyon veya çelişen debi sınırları | Yetersiz koruma ya da geçersiz çalışma aralığı | Profil, tablo ve sınırlar denetlenir. Ortak referans verisindeki hata ayrıca incelenmelidir. |
| Valfin açık konumda sıkışması | Yakıt akışının komuta rağmen sürmesi | Gerçek valf konumu izlenmeli ve bağımsız müdahale yolu sınanmalıdır. |
| Gereksiz koruma isteği | Elektrik üretiminin kesilmesi | Koruma kilidi ve yeniden devreye alma mantığı sınandı. Yedek beslemeye geçiş doğrulanmalıdır. |

## 5. Hata ağacı analizi (FTA)

[Beş hata ağacı ve asgari kesme kümeleri](assurance/fta.md) sürekli aşırı hız, izin verilen süreyi aşan ısıl zorlanma, giderilemeyen kompresör kararsızlığı, gerekli elektrik gücünün kaybı ve geçersiz deney kaydının kabul edilmesini ele alır.

Örneğin bir hesaplama hatasının sürekli aşırı hıza yol açabilmesi için hatalı komutun denetimden geçmesi ve bağımsız aşırı hız korumasının zamanında müdahale edememesi gerekir. Ortak bir ölçüm, güç kaynağı veya kalibrasyon hatası iki işlevi birlikte etkileyebilir. İkinci sürümde bu ortak nedenler ayrı ele alındı. Komutun reddedilmesiyle elektrik üretiminin kesilebileceği durumlar da güç kaybı ağacına eklendi.

## 6. Düzeltmeler ve doğrulama deneyleri

İlk sürümde geçersiz bir hız ölçümü, yakıt sınırlandırıldıktan sonra sonlu bir komuta dönüşebiliyordu. Ayrıca öngörü denklemlerinde sayısal tekillikler ve yakıt alt sınırının üst sınırı aştığı durumlarda hatalı komut üretimi görüldü. İkinci sürümde [MPC hesaplaması](controllers200/mpc_law.m) ortak bir işlevde toplandı. [Komut alıcısı](controllers200/mpc_frame.m) veri yaşını, sıra numarasını ve kalibrasyon kimliğini denetliyor. Arıza sonrası normal çalışmaya dönüş için geçerli veriler, eşzamanlama, açık bir sıfırlama komutu ve yeni bir veri çerçevesi gerekiyor.

Üçüncü sürümde [MPC modeli](controllers200/TG200_MPC.slx) 200 bloktan oluşuyor. [Çalıştırma betiği](controllers200/NATIVE.md), kip 1 için bu alt sistemi TG200 modeline bellekte bağlıyor. Diskteki ana model özgün biçimini koruyor. [İzlenebilirlik matrisi](assurance/model_trace.csv) her gereksinimin blok yolunu veya ayrı doğrulama kapsamını gösteriyor. [Raporun](assurance/TG200-Izlenebilirlik.pdf) son bölümünde 14 Simulink görünümü yer alıyor.

| Gereksinim sonucu | İlk sürüm | İkinci sürüm | Üçüncü sürüm |
|---|---:|---:|---:|
| Model düzeyindeki kontrolleri geçti | 27 | 41 | **53** |
| Başarısız | 11 | 0 | **0** |
| Kısmen doğrulandı | 3 | 3 | 3 |
| Doğrulaması açık | 7 | 4 | 4 |
| **Toplam** | **48** | **48** | **60** |

İlk sürümde başarısız olan 11 gereksinimin tamamı, gereksinim ifadeleri ve başarım eşikleri değiştirilmeden model kontrollerini geçti. Aynı hata birden fazla düzeyi etkileyebildiği için 11 sayısı bağımsız yazılım kusurlarının sayısını göstermez.

- **Kapalı çevrim deneyleri.** Nominal tırmanış, sekiz parametre değişimi ve zorlama çevrimi üç kez çalıştırıldı. Son seride geçersiz tablo girişini önleyen anahtar da devredeydi. Her serideki 150.010 örnek [diğer iki serideki kayıtlarla](assurance/native_replay.csv) bire bir eşleşti. Önceki sürüme göre hız izleme ve nominal işletme sınırı ölçütlerindeki farklar kendi birimlerinde 10⁻⁶’nın altında kaldı.
- **Simulink deneyleri.** [41 doğrudan kontrol](assurance/native_tests.csv) ve [13 alt sistem taraması](assurance/native_boundaries.csv) yapıldı. V6 deneyinin son örneğindeki fark, eski gürültü dizisinin son indisinden kaynaklanıyordu. [Karşılaştırma](assurance/endpoint.csv) bu indisin etkisini gösteriyor.
- **Bileşen deneyleri.** [78 sonuç kaydı](assurance/components.csv) tekillikleri, sayısal taşmayı, kalibrasyon tablosunu, yakıt sınırlarını ve valf dinamiğini kapsıyor. Bazı kayıtlar birden fazla deney girdisini bir araya getiriyor.
- **Hata enjeksiyonu ve komut alıcısı.** [147 kontrol](assurance/frames.csv) kapsamında eksik veya eski veri, zaman aşımı, eşzamanlı arızalar, koruma önceliği ve yeniden devreye alma sınandı. Alıcı, sürekli zamanlı Simulink çevriminden ayrı bir modelde, benzetilmiş saatle çalıştırıldı.

### Doğrulamanın sınırları ve sonraki deneyler

Üç gereksinim için başlatma ve kayıt işlevlerinin bütünleşik doğrulaması eksiktir. Dört açık gereksinim bağımsız fiziksel korumayı, valf konumunun izlenmesini ve hedef işlemcide zamanlamayı kapsar. Benzetimdeki 2,5 ms çözüm adımı, gömülü yazılımın aynı sürede çalışacağını kanıtlamaz.

Gerçek kompresör haritasının ölçülmesi, sıcaklık algılayıcısı ile valf gecikmelerinin belirlenmesi ve bağımsız korumanın yük kaybı sırasında donanım üzerinde sınanması gerekir. Bu çalışma araştırma amaçlıdır. DO-178C uygunluğu, uçuşa elverişlilik veya donanım üzerinde emniyetli çalışma henüz gösterilmemiştir.

[İkinci ve üçüncü sürümlerin karşılaştırması](assurance/evidence.md) · [11 gereksinim için düzeltmeler](assurance/changes.md) · [İlk sürüm kayıtları](assurance/before/) · [Güncel benzetim verileri](assurance/model.csv)

## 7. Çalışmayı yineleme ve kaynaklar

Model MATLAB R2018b, Simulink ve NASA T-MATS v1.3.3 ile çalıştırıldı. [Kurulum ve benzetim kılavuzu](REPRODUCE.md) karşılaştırma deneylerini, [doğrulama kılavuzu](assurance/verification.md) ise MPC deneylerinin yeniden çalıştırılmasını açıklar. Kayıtlı sonuçları denetlemek için depo kök dizininde `python assurance/check.py` komutunu çalıştırın.

[Türkçe tez ve kaynakça](thesis/TEZ.md) · [İngilizce tez](thesis/TurboGenControl.pdf) · [İkinci teknik inceleme](reviews/round-2.md) · [İnceleme sonrası düzeltmeler](reviews/resolution.md) · [İngilizce teknik raporlar](assurance/README.md)
