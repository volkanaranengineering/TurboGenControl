# TG200’de yakıt debisiyle mil hızı kontrolü

200 kW’lık bir türbojeneratörde referans izleme ve işletme sınırlarının korunması

[Tez (PDF)](thesis/TurboGenControl-TR.pdf) · [Tam metin](thesis/TEZ.md) · [Terim tercihleri](thesis/TERIMLER.md) · [English](README.en.md) · [MPC gereksinimleri, doğrulama ve emniyet analizleri (İngilizce)](assurance/README.md)

Değişen mil hızı referansını hangi kontrolör en küçük hatayla izler? Yanma odası çıkış sıcaklığı ve kompresörün pompaj marjı yakıt debisini sınırladığında bu sıralama nasıl değişir? Bu çalışmada altı kontrolör 40 saniyelik bir tırmanış kesitinde karşılaştırılmış, bunlardan üçü ayrıca 15 saniyelik bir ivmelenme deneyinde incelenmiştir. Tırmanış komutları ile başlangıç modeli için karşılaştırma verileri, 30 dakikalık sentetik bir görev profilinden alınmıştır.

Nominal tırmanışta kök ortalama kare hatanın (RMSE) en düşük değeri 0,1299 dev/dak’tır. Bu değer, yerel modeli mil hızına göre güncellenen doğrusal model öngörülü kontrol (MPC) ile elde edilmiştir. Sekiz deneyin her birinde tüm kayıt süresi için RMSE hesaplanmıştır. En kötü durum RMSE’sini 2,252 dev/dak ile ikinci dereceden ileri besleme, oransal-integral (PI) kontrol ve bozucu giriş gözlemcisini (DOB) bir araya getiren yapı en aza indirmiştir. Sekiz deneyde gözlenen en büyük mutlak hız hatası, kazançları mil hızına göre ayarlanan H∞ kontrolöründe en düşüktür (31,03 dev/dak). Altı tasarımın beşinde en büyük sapma, yakıtın alt ısıl değerindeki değişimin uygulandığı ilk 0,12 saniye içinde görülmüştür.

Hızlı ivmelenme sırasında her üç kontrolörde de yakıt debisini önce pompaj marjı, ardından yanma odası çıkış sıcaklığı sınırlamıştır. Nominal eğriye göre hesaplanan marj, varsayılan %15 alt sınırının üzerinde kalmış, sıcaklık 1.350 K’yi aşmamıştır. Alternatif kompresör eğrisine göre ise her üç tasarımda da marj 5,5 saniyeden uzun süre sınırın altında kalmıştır. Benzetimler yakıt seçicinin çalıştığını göstermektedir. Gerçek kompresörün pompaja karşı korunduğu henüz deneysel olarak doğrulanmamıştır.

![Hızlı ivmelenme sırasında mil hızı ve izleme hatası](figures/tr/recovery.png)

Aynı yakıt debisi sınırları altında başlangıçtaki hız açıkları birbirine yakınken toparlanma davranışları farklıdır. Kırmızı çizgi 45.000 dev/dak’lık hız referansını gösterir. Zamanın başlangıcı zorlama deneyinin başlangıcıdır.

## 7   Nominal tırmanış sonuçları

Her kontrolör için üç ayar denenmiştir. Nominal sınırları sağlayan ayarlar arasından RMSE’si en düşük olan seçilmiştir. Seçilen altı benzetim hem 18 ayar denemesinin hem de 54 satırlık karşılaştırmanın içinde yer alır. Bu nedenle iki sayı toplanarak bağımsız deney sayısı elde edilemez.

|Kontrolör|1. ayar|2. ayar|3. ayar|Seçilen
|---|---|---|---|---
|Hıza bağlı MPC|0,14972|0,13542|0,12991|3
|Uyarlamalı|0,14904|0,13479|0,13228|3
|İleri besleme + PI + DOB|0,15673|0,14184|0,16701|2
|Hıza bağlı H∞|0,25356|0,16744|0,14797|3
|Tersleme + ESO|0,18422|0,14791|0,14025|3
|Referans düzenleyicili PI|0,15519|0,13725|0,13334|3

*Çizelge 1. Tırmanışta RMSE (dev/dak). Altı kontrolörün beşinde seçilen değer, taranan aralığın uç noktasındadır. Bu aralığın dışında daha iyi bir ayar bulunabilir.*

|Kontrolör|RMSE|Tepe|Ortalama hata|En düşük SM (%)|En yüksek T4 (K)
|---|---|---|---|---|---
|Hıza bağlı MPC|0,1299|0,3131|+0,1247|24,774|1041,01
|Uyarlamalı|0,1323|0,5443|+0,1250|24,764|1041,01
|İleri besleme + PI + DOB|0,1418|0,8102|+0,1261|24,767|1041,01
|Hıza bağlı H∞|0,1480|0,3865|+0,0907|24,782|1041,01
|Tersleme + ESO|0,1403|0,7174|+0,1247|24,768|1041,01
|Referans düzenleyicili PI|0,1333|0,5398|+0,1267|24,766|1041,01

*Çizelge 2. Görevin 218–258. saniyelerinde seçilen ayarların başarımı. İlk üç ölçüt dev/dak cinsindendir. Tepe, en büyük mutlak hız hatasıdır. SM nominal tepe eğrisinden hesaplanmıştır.*

MPC ile uyarlamalı kontrolör arasındaki RMSE farkı MPC lehine 0,00237 dev/dak iken tepe hataları arasındaki fark 0,231 dev/dak’tır. H∞ kontrolörü tepe hatasında ikinci, RMSE’de altıncı sıradadır. Dolayısıyla tepe hatasını küçültmek, tüm çevrim boyunca hatayı aynı ölçüde azaltmayabilir. Altı kontrolörün yaklaşık 0,97145 kg yakıt tüketmesi ve T4 değerlerinin neredeyse aynı olması, benzer yük koşullarında çalıştıklarını gösterir.

Tırmanışta nominal pompaj marjı alt sınıra göre geniş bir pay bırakır. Alternatif eğride ise en düşük marjlar yaklaşık %9,4’tür. Bu kesit gerçek kompresörün pompaja karşı korunduğunu doğrulamaya yeterli değildir.

## 8   Gürbüzlük deneyleri

Seçilen her kontrolörle tırmanış benzetimi sekiz kez tekrarlanmıştır. Her deneyde başlangıç anından itibaren tek bir etken değiştirilmiş, diğer koşullar korunmuştur. Yakıtın, gaz yolunun ve elektrik sisteminin başlangıç değerleri nominal denge noktasından alınmıştır. Yakıtın alt ısıl değerindeki değişim, aynı debide yanma odasına giren enerjiyi hemen değiştirir. Bu deney, farklı bir yakıtla dengeye ulaşmış bir sistemin davranışından çok, ani bir model uyumsuzluğunun etkisini gösterir.

|Deney|Uygulanan değişiklik|Sabit tutulan
|---|---|---
|1 ve 2|Toplam eylemsizlik momenti ×0,8 veya ×1,2|Kontrolör modelleri
|3|Valf zaman sabiti 30 ms’den 60 ms’ye|Öngörüdeki zaman sabiti
|4 ve 5|Alt ısıl değer ×0,95 veya ×1,05|Başlangıç debisi
|6|Geri beslemede 2 dev/dak etkin değerli gürültü|Hesapta gerçek mil hızı
|7 ve 8|Yük kestirimi ×0,95 veya ×1,05|Elektriksel güç talebi

Gürültü deneyinde her kontrolöre, rastgele sayı üretecinin başlangıç değeri 200 seçilerek oluşturulan aynı Gauss dizisi uygulanmıştır. Dizinin örnek ortalaması çıkarılmış ve etkin değeri 2 dev/dak’a ayarlanmıştır. 400 Hz’lik örnekler arasında doğrusal ara değerleme yapılarak gürültü hız algılayıcısının çıkışına eklenmiştir. Tek bir gürültü gerçekleşimi ve bant genişliği incelendiğinden anakütle varyansı kestirilmemiştir.

### 8.1   Sonuçların birleştirilmesi

m kontrolörü ve j deneyi için R_mj, kayıt boyunca hesaplanan RMSE’yi, P_mj ise en büyük mutlak hatayı göstersin. Sekiz deneye eşit ağırlık verilerek betimsel bir ortalama hesaplanır. Deney koşullarının gerçekleşme olasılıkları hakkında varsayım yapılmaz.

~~~text
Ortalama(m) = Σ R_mj / 8         En kötü(m) = maxⱼ R_mj
Tepe(m) = maxⱼ P_mj                Geç(m) = maxⱼ RMSE_mj[220, 258]
~~~

|Kontrolör|Ortalama|En kötü|Tepe|Geç
|---|---|---|---|---
|Hıza bağlı MPC|1,040|2,458|34,98|0,548
|Uyarlamalı|5,609|37,816|64,84|38,798
|İleri besleme + PI + DOB|0,942|2,252|35,29|1,079
|Hıza bağlı H∞|1,597|3,566|31,03|0,914
|Tersleme + ESO|0,985|2,284|36,54|1,103
|Referans düzenleyicili PI|1,051|3,006|39,92|0,853

*Çizelge 3. Tüm değerler dev/dak cinsindendir. Ortalama, sekiz RMSE’nin aritmetik ortalamasıdır. En kötü ve Tepe sütunları sırasıyla RMSE ve mutlak hatanın sekiz deneydeki en büyük değerlerini verir. Geç sütunu, ilk iki saniye dışarıda bırakıldığında elde edilen en yüksek RMSE’dir. Başlangıç uyumsuzluğunun etkisi bu aralığa da taşabilir.*

## 8.2   Başarım sıralamasını değiştiren koşullar

![8.2   Başarım sıralamasını değiştiren koşullar](figures/tr/six_comparison.png)

*Şekil 4. Renkler her sütunda ayrı ayrı belirlenmiştir. Koyu yeşil, ilgili koşulda en düşük hatayı gösterir. AİD, yakıtın alt ısıl değeridir (LHV).*

PI + DOB, kayıt süresinin tamamında hem ortalama hem de en kötü durum RMSE’si bakımından en iyi sonucu vermiştir. H∞, sekiz deneydeki en büyük mutlak hatayı ve gürültü deneyindeki tepe hatasını en düşük düzeyde tutmuştur. Eylemsizlik momenti değiştiğinde ve ölçüme gürültü eklendiğinde en düşük RMSE’yi MPC sağlamıştır. Kontrolör seçimi, sapmanın ne kadar sürdüğüne ve tek bir büyük sapmaya ne ölçüde önem verildiğine bağlıdır.

Altı kontrolörün beşinde en büyük mutlak hata, alt ısıl değerin düşürüldüğü deneyin başlangıcından 0,078–0,118 s sonra oluşmuştur. Bu deneyde ilk iki saniye değerlendirme dışı bırakıldığında MPC’nin RMSE’si 2,458’den 0,167 dev/dak’a, PI + DOB’ninki ise 2,252’den 0,145 dev/dak’a düşmüştür. Sekiz deneyin 220–258 s aralığı için en kötü durum RMSE’sini en aza indiren kontrolör MPC’dir. Dolayısıyla başlangıç geçişi ile yük değişimlerini ayrı değerlendirmek gerekir.

Toplam 54 benzetimin tamamı nominal %15 marj ve 1.350 K sıcaklık ölçütlerini sağlamıştır. En düşük nominal marj %21,40, en yüksek T4 ise 1.101,83 K’dir. Alternatif eğriye göre 53 benzetimde marj kayıt boyunca, kalan benzetimde ise 16.001 örneğin 14.764’ünde %15’in altındadır. Tırmanışta gerçek yakıt debisinin ortak üst sınıra ulaştığı bir örnek kaydedilmemiştir.

## 11.3   Zorlama deneyi sonuçları

|Kontrolör|RMSE|En büyük hız açığı|Pozitif tepe|Son hata
|---|---|---|---|---
|MPC|252,44|1433,49|180,87|−0,172
|PI + DOB|253,76|1438,09|180,53|+0,002
|H∞|253,02|1436,95|65,46|−6,330

*Çizelge 4. Değerler dev/dak cinsindendir. Pozitif tepe, gerçek hızın anlık referansı en fazla ne kadar aştığını gösterir. Hız açığı mutlak değer olarak verilmiştir.*

|Kontrolör|En düşük SM (%)|En yüksek T4 (K)|Pompaj (s)|Sıcaklık (s)|Alt. eğri (s)
|---|---|---|---|---|---
|MPC|15,495|1343,82|0,6675|0,7050|5,6375
|PI + DOB|15,493|1343,82|0,6575|0,5450|5,6475
|H∞|15,494|1343,82|0,6600|0,5000|5,5050

*Çizelge 5. Pompaj ve sıcaklık sütunları ilgili sınırlayıcının etkin kaldığı süreyi gösterir. Son sütun, alternatif eğriye göre marjın %15’in altında kaldığı süredir. Son deneylerde üç kontrolör de nominal pompaj marjı ve sıcaklık sınırlarını sağlamıştır.*

En düşük RMSE ve en küçük mutlak tepe hatası MPC ile elde edilmiştir. En büyük ve en küçük RMSE arasındaki fark yalnızca 1,32 dev/dak olup MPC’nin RMSE’sinin yaklaşık %0,52’sidir. H∞, MPC’ye göre pozitif tepeyi yaklaşık %64 azaltmış, ancak deney sonunda daha büyük bir hız hatası bırakmıştır. Her üç kontrolörde en büyük hız açığı, 45.000 dev/dak’lık referansın yaklaşık %3,2’sidir.

Tasarım tercihi öncelikli başarım ölçütüne bağlıdır. Bu ivmelenme deneyinde izleme hatasının küçültülmesi öncelikliyse MPC, referans hızının aşılması daha ağır cezalandırılıyorsa H∞ öne çıkar. Deney sonundaki hatanın küçük olması isteniyorsa PI + DOB avantajlıdır. Tek bir sayısal ölçüt bu üç önceliği birlikte yansıtmaz.

### 11.4   Karşılaştırmanın kapsamı

Zorlama deneyinde yalnızca bu üç kontrolör incelenmiştir. Valf ve algılayıcı dinamikleri ortak tutulmuş, ancak yerel modeller, sınırlar ve integrasyon kuralı tırmanıştakinden farklı seçilmiştir. İki çevrimin RMSE değerlerini doğrudan karşılaştırmak, yük talebi, kullanılabilir güç, basınç irtifası ve kontrolör kalibrasyonundaki değişimlerin etkilerini birbirine karıştırır.

## 12   Sonuçlar ve gelecek çalışmalar

### 12.1   Kontrolör seçimi

Bir sonraki benzetim çalışmasında nominal izleme başarımı için hıza bağlı MPC’nin, tüm kayıt süresindeki gürbüzlük için PI + DOB’nin karşılaştırma ölçütü olarak kullanılması önerilir. H∞, sekiz tırmanış deneyindeki en büyük mutlak hatayı ve hızlı rampadaki pozitif tepeyi en düşük düzeyde tutmuştur. Hızlı rampada en küçük mutlak tepe hatası ise MPC’ye aittir. Bu bulgular, incelenen koşullar için üç tasarımın ileri incelemeye alınmasını destekler. Uçuşta kullanıma onay vermek için yeterli değildir.

Tırmanışta sabit yükte uzun süre kalınması, ortalama hatanın RMSE üzerindeki etkisini artırır. Hızlı rampada ise başlangıçtaki büyük hız açığı, ortak yakıt sınırlayıcısının devrede olduğu zaman aralığına rastlar. Bu deneylerde yakıt sınırının etkisi valf ve algılayıcı dinamiklerinin etkilerinden ayrıştırılmamıştır. Dolayısıyla nominal RMSE’nin küçük olması, büyük bozucular altında da hatanın küçük kalacağını göstermez. Uyarlamalı kontrolör örneğinde nominal RMSE’ye göre seçilen ayarın ek gecikmeye karşı duyarlı olduğu görülmüştür.

### 12.2   Tasarım kararını etkileyebilecek deneyler

Öncelikle kompresörün sabit düzeltilmiş hız eğrileri ölçülmeli, düzeltilmiş debi ve basınç oranındaki belirsizlikler belirlenmelidir. İzin verilen yakıt debisi ile pompaj marjı bu eğrilerden yeniden hesaplanarak geçici rejim benzetimleri yinelenmelidir. Yalnızca benzetim sonrasındaki marj hesabını değiştirmek yakıt komutlarını etkilemez. Bu nedenle farklı bir kompresörün izleyeceği yörüngeyi belirlemeye yetmez.

Alt ısıl değerin ani değişimi ile farklı bir yakıt kullanılarak dengeye ulaşılmış durum ayrı ayrı incelenmelidir. İkinci durumda başlangıçtaki denge noktaları yeniden hesaplanmalı ve aynı yük değişimleri uygulanmalıdır. Doğrulama için ayrı bir giriş profili ve farklı gürültü gerçekleşimleri kullanılmalıdır. Eylemsizlik momenti, alt ısıl değer, algılayıcı gecikmesi ve valf zaman sabiti birlikte değiştirilmelidir. Her deneyde kontrolörlerin iç komutları, referans düzenleyicinin ölçek katsayıları ve doyma durumları kaydedilmelidir.

Ayrıca zaman adımı küçültüldüğünde çözümün yakınsaması, ayrık zamanlı gerçeklemenin gecikmesi ve hedef işlemcideki yürütme süresi incelenmelidir. Referansın izin verilen değişim hızı belirlenmeden önce yük atma, ısıl yönetim ve bara kısıtları sistem düzeyindeki amaç fonksiyonuna katılmalıdır. Modelle hesaplanan sınırlar kullanılmadan önce eyleyici dinamikleri ve gaz yolu ölçümleri doğrulanmalıdır.

### 12.3   İncelemenin sınırları

İncelemede hesaplar, tanımlar, kaynak koduyla tutarlılık ve deney kayıtlarının kökeni denetlenmiştir. Bu inceleme donanım deneylerinin, bağımsız sertifikasyonun veya akademik hakem değerlendirmesinin yerini tutmaz. Yayın öncesi denetimde seçili ölçütler yeniden hesaplanmıştır. Yeniden derlenen modelle yinelenen bir MPC zorlama deneyinde 17 veri sütununun tamamı arşivle aynı sonucu vermiştir. Deneylerin tümü yeniden yürütülmemiştir.

## Veriler ve kaynak kodu

[Görev profili](mission30/) · [Sistem modeli](TG200/) · [Kontrolörler ve benzetim kayıtları](controllers200/) · [54 deneyin sonuçları](controllers200/six_cases.csv) · [Zorlama deneyi](controllers200/stress_results.csv)

## Deneylerin yinelenmesi ve inceleme kayıtları

[Yineleme kılavuzu](REPRODUCE.md) · [İkinci teknik inceleme](reviews/round-2.md) · [Düzeltmeler](reviews/resolution.md) · [İngilizce tez](thesis/TurboGenControl.pdf)

Bu sayfa Türkçe tez kaynağından üretilmiştir. Türkçe şekiller için `python tools/plots_tr.py`, tez ve bu sayfa için `python tools/publish.py --tr` komutlarını depo kök dizininde çalıştırın. Kod, veri sütunları ve önceki inceleme kayıtları özgün dilindedir.
