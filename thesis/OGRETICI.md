# TG200’de model öngörülü hız kontrolü

[PDF sürümü](TG200-Ogretici.pdf) · [Simulink modeli](../controllers200/TG200_MPC.slx) · [Deney kaydı](../controllers200/stress_MPC.csv)

## 1. Yük artarken mil hızı neden geride kalır?

TG200’de türbin ve jeneratör aynı mile bağlıdır. Elektrik yükü artınca jeneratörün milden çektiği güç artar. Aynı anda milin hızlanması istenirse türbinin hem ek yükü karşılaması hem de dönel kütleye enerji kazandırması gerekir. Yakıt debisinin ne kadar artırılabileceğini ise kompresör ve yanma odasının çalışma koşulları belirler.

### Özet

Bu öğreticide 200 kW gücündeki TG200 benzetimi üzerinden bir yakıt komutunun nasıl hesaplandığını, neden sınırlandığını ve sonucunun nasıl sınandığını inceleyeceğiz. Zorlama çevriminde en büyük hız açığı 1.433,49 dev/dak’tır. Hata kareleri toplamının %96,53’ü 1 ile 2. saniyeler arasında oluşur. Bu yüzden önce bu aralığı incelemek, tek bir ortalamaya bakmaktan daha açıklayıcıdır.

![Şekil 1. Zorlama çevriminin ilk üç saniyesinde referans ve mil hızı.](hiz.svg)

### Şekli okuyalım

Referans 1,0 ile 1,5 s arasında 43.000’den 45.000 dev/dak’a yükselirken yük 150’den 170 kW’a çıkar. Rampanın sonunda mil hızı 43.566,51 dev/dak’tır. Referans artık sabittir, fakat mil hızlanmayı sürdürür. Açığın en büyük olduğu anı açıklamak için yakıt komutunu, valften geçen debiyi ve sınırları birlikte izlemek gerekir.

Bu çalışma arşivlenmiş [zorlama çevrimini](../controllers200/stress_MPC.csv) kullanır. Yeni Simulink modelinin sonuçlarıyla karşılaştırma için son bölümdeki betiği çalıştırabilirsiniz.

> Okuma anahtarı • Türkçe yayınlarda kullanılan model öngörülü kontrol (MÖK) terimini benimsiyoruz [1, 2]. Simulink modeli ve veri dosyalarıyla eşleştirmeyi kolaylaştırmak için bundan sonra MPC kısaltmasını kullanacağız.

## 2. Denge debisinden öngörüye

Milin hareketini anlamak için güç dengesini yazalım. J eşdeğer eylemsizlik momenti, ω açısal hız, Pₜ türbinin verdiği güç, Pₖ kompresörün çektiği güç ve Pᵧ jeneratörün milden çektiği mekanik güç olsun. Diğer kayıpları Pₛ ile gösterelim. Güçler watt, ω ise rad/s cinsindendir.

`J ω (dω/dt) = Pₜ − Pₖ − Pᵧ − Pₛ`

Sağ taraf sıfırsa mil sabit hızla döner. MPC her hesapta ayrıntılı gaz yolu denklemlerini çözmek yerine önce bu dengeyi sağlayacak yakıt debisini kestirir. Ardından yerel doğrusal model ile denge çevresindeki hız değişimini öngörür.

### Adım 1 • İleri besleme

Zorlama çevriminde yük kestirimi P̂ (kW), hız referansı r ve ölçülen hız n (dev/dak) olsun. n₀ modelin merkez hızıdır. Boyutsuz değişkenler u ve v ile denge debisi F şu şekilde hesaplanır.

`u = (P̂ − 175) / 25         v = (r − n₀) / 1.000`

`F = c₀ + c₁u + c₂v + c₃u² + c₄uv + c₅v²`

Örneğin 150, 175 ve 200 kW için u sırasıyla −1, 0 ve 1 olur. F hesabında istenen hız kullanılır. Yerel modelin katsayılarını belirlerken ise ölçülen hız kullanılır. İki hızın birbirine karıştırılması özellikle ivmelenme sırasında öngörüyü değiştirir.

### Adım 2 • Çalışma noktasını belirleme

Ölçülen hızın merkez hızdan ölçeklenmiş farkı [−1, 1] aralığında tutulur. Bu değerden iki katsayı elde edilir. g yakıt debisi değişiminin ivmeye etkisini, a ise hız sapmasının kendi değişim hızına etkisini gösterir. Bu seçim, kazanç sıralama yaklaşımının yerel modele uygulanmasına örnektir [1].

### Adım 3 • Zaman ölçeklerini ayırma

Valfin öngörü modelindeki zaman sabiti τ = 30 ms’dir. Öngörü noktaları 5, 10, …, 50 ms sonrasına aittir [2]. Benzetim çözücüsünün sabit adımı 2,5 ms’dir. Bu üç sürenin hiçbiri hedef işlemcide ölçülmüş bir görev süresi değildir.

> Simulink’te izleyin • Schedule alt sisteminde N19 algılanan hızı, N36 denge debisini üretir. N41 ve N42 yerel katsayıları verir. Tırmanışta yük merkezi 190 kW, yük ölçeği 10 kW ve hız ölçeği 125 dev/dak olarak değişir.

## 3. On öngörüden tek komuta

Her hesap anında referansı ve yerel katsayıları öngörü ufku boyunca sabit tutalım. Ölçülen hıza göre kontrol hatası e = r − n, valften geçen debi f, integral düzeltmesi b olsun. Denge komutu F + b üzerine tek bir δ düzeltmesi eklenecektir. Karar değişkeninin bütün ufuk boyunca aynı olması çözümü basitleştirir.

### Hız sapmasını iki parçaya ayırma

x öngörülen hızın referanstan farkı, z ise debinin F + b değerinden farkı olsun. Başlangıçta x(0) = −e ve z(0) = f − F − b olur. Doyma öncesi öngörü denklemleri şöyledir.

`dx/dt = a x + g z                 τ dz/dt = δ − z`

Bir h anında öngörülen hızın referanstan farkını y + Sδ biçiminde yazabiliriz. y ek düzeltme yapılmazsa oluşacak sapmadır. S ise düzeltmenin etkisidir. Birinci dereceden valf modeliyle yerel hız denkleminin çözümü şu katsayıları verir.

`E = exp(ah)       L = (E − 1)/a       B = [E − exp(−h/τ)]/(a + 1/τ)`

`y = −E e + g B (f − F − b)                 S = g (L − B)`

Başlangıçta h = 0 için y = −e ve S = 0 elde edilir. Bu, valf komutunun mil hızını bir anda değiştiremeyeceğini gösterir. a = 0 için L = h, a = −1/τ için B = h exp(−h/τ) alınır. Horizon alt sisteminin iki hesap kolu, sıfıra yakın paydalarda sayısal duyarlılık kaybını azaltır.

### En küçük maliyeti bulma

Jₘ maliyeti on hız sapmasının kareleri toplamı ile düzeltme cezasından oluşur. Aşağıdaki toplamlar i = 1,…,10 içindir. ρ = 10⁶ değeri modelin dev/dak ve lbm/s birimleri için seçilmiştir.

`Jₘ(δ) = Σ (yᵢ + Sᵢ δ)² + ρ δ²`

`δ* = −Σ(Sᵢ yᵢ) / [Σ(Sᵢ²) + ρ]             q = F + b + δ*`

Türevi sıfıra eşitleyince bu çözüm çıkar. İkinci türev 2[Σ(Sᵢ²) + ρ] pozitif olduğundan çözüm tektir. q henüz sınırlandırılmamış debi komutudur. Hesap bir sonraki değerlendirmede yeni ölçümlerle tekrarlanır.

> Kendinizi sınayın • Tüm Sᵢ değerleri sıfırsa ne olur? Düzeltme de sıfır olur. Öngörü modeli, yakıtın seçilen ufukta hızı değiştirebildiğini göstermiyorsa ceza terimi gereksiz bir düzeltmeyi önler.

## 4. Hangi sınır yakıtı belirliyor?

Pompaj sınırına karşılık gelen debi qₚ ve sıcaklık sınırına karşılık gelen debi qₜ ölçülen hıza göre iki ayrı tablodan doğrusal ara değer hesabıyla bulunur. Valfin izin verilen debi aralığı [fₘᵢₙ, fₘₐₓ] olsun. Aralık geçerliyse seçilen komut aşağıdaki gibidir.

`qₛ = maks(fₘᵢₙ, min(q, fₘₐₓ, qₚ, qₜ))`

### Çözümlü örnek • t = 1,675 s

Deney kaydında bu anda ham komut 0,353664 lbm/s, valf üst sınırı 0,089880 lbm/s’dir. Pompaj için 0,048061 lbm/s, sıcaklık için 0,048047 lbm/s bulunur. En küçük üst sınır sıcaklığa aittir. Alt sınır da daha küçük olduğundan seçilen komut 0,048047 lbm/s, yani yaklaşık 0,021794 kg/s olur.

![Şekil 2. Debi üst sınırları ve seçilen komut. Komut düşük olan sınırı izler.](sinir.svg)

Tam bu anda T₄ = 1.340,11 K ve pompaj marjı %15,675’tir. Sıcaklık henüz 1.350 K’ye ulaşmadan sıcaklığa bağlı debi sınırı etkinleşmiştir. Alt sistem, ölçülen sıcaklığı eşikle karşılaştırarak açılan bir anahtar gibi çalışmaz. Hıza göre hazırlanmış tablodan izin verilen debiyi okur.

### Valf komutu nasıl izler?

Aynı anda valften geçen debi 0,021656 kg/s’dir. Komutla arasındaki farkı valf dinamiği açıklar. (qₛ − f) / τᵥ eğimi ±R aralığıyla sınırlanır. τᵥ benzetilen valfin zaman sabitidir. R = 0,066667 lbm/s² alınmıştır. Birim dönüşümü için 1 lbm = 0,45359237 kg kullanılır.

> İntegral yığılması • Gerçekleşmeyen komut ℓ = q − f − τᵥ df/dt olarak hesaplanır. Zorlamada |ℓ| > 10⁻¹⁰ lbm/s ise ve ℓ ile 0,00020 e aynı işareti taşıyorsa integral durdurulur. Tırmanışta geri hesaplama uygulanır ve db/dt = 0,00020 e − 10 ℓ olur.

## 5. Başarımı hangi ölçütle değerlendirelim?

Deney dosyasındaki işaretli hız sapması d = n − r olarak kaydedilir. Denetleyicide kullanılan e = r − n bunun ters işaretlisidir. Bu ayrım, aşım ile hız açığını yorumlarken önemlidir. N kayıt noktası için iki ölçütü birlikte hesaplayalım.

`RMSE = √[Σ dᵢ² / N]                  En büyük mutlak hata = maks |dᵢ|`

### Altı denetleyicinin karşılaştırılması

Tipik tırmanışta altı denetleyici aynı 40 s boyunca sınandı. MPC’nin nominal RMSE değeri 0,1299 dev/dak’tır. Sekiz değişim deneyinde en kötü RMSE’yi en düşük tutan yöntem ileri besleme, PI ve bozucu giriş gözlemcisini birleştiren denetleyicidir (2,252 dev/dak). En büyük mutlak hatayı en düşük tutan ise H∞ denetleyicisidir (31,03 dev/dak).

![Şekil 3. Sekiz ayrı değişim deneyinde her denetleyicinin en yüksek RMSE değeri, dev/dak.](gurbuzluk.svg)

### Sınırlayıcı etkinliği ve sınır aşımı

15 s süren zorlama deneyinde MPC’nin RMSE değeri 252,44 dev/dak’tır. Pompaja bağlı sınırlayıcı 0,6675 s, sıcaklığa bağlı sınırlayıcı toplam 0,7050 s etkindir. Sıcaklık sınırı iki ayrı zaman aralığında komutu belirler. Buna karşın 6.001 örnekte T₄ en çok 1.343,82 K, nominal pompaj marjı en az %15,495 olur.

Pompaj marjını aynı düzeltilmiş hızda okuyalım. Π basınç oranı, W düzeltilmiş kütlesel debi, yıldızlı değerler ise seçilen sınır eğrisindeki büyüklüklerdir.

`SM (%) = 100 [(Π* / Π) (W / W*) − 1]`

> Sonuç • Aynı çalışma noktaları alternatif eğriyle değerlendirilince en düşük marj %2,859’a iner. %15 eşiğinin altında geçen süre 5,6375 s’dir. Bu fark, gerçek kompresör sınırına ilişkin belirsizliğin denetleyici karşılaştırmasından ayrı değerlendirilmesi gerektiğini gösterir.

## 6. Bir gereksinimi modelde doğrulama

SYS-06, yanma odası çıkışındaki toplam sıcaklığın her kayıt anında 1.350 K veya altında kalmasını ister. Bu koşulu incelemek için komutun nasıl seçildiğini ve benzetilen sistemin nasıl yanıt verdiğini ayrı ayrı denetleyin.

### 1 • Sınırı üreten blokları bulun

TG200_MPC/MPC altında Protection alt sistemini açın. HLR-06 için MPC-11, N130 ve N131 bloklarında iki üst sınırı hesaplar. MPC-13 için N134–N136 blokları komutu izin verilen aralığa getirir. TB-06 deneyinde her profil için 65 hızda yedişer komut denenir. Böylece eşitlik durumları da kapsanır.

### 2 • Sistem yanıtını ölçün

TS-06 deneyinde yanma odası çıkışındaki s4 işaretini izleyin. Modelde Rankine cinsinden kaydedilen toplam sıcaklığı 1,8’e bölerek kelvine çevirin. CSV’deki T4_K sütunu zaten kelvin cinsindendir. On koşulun tamamında üst sınırı aşan örnek sayısı sıfırdır. Yalnızca komut seçicisini sınamak bu sonucu göstermeye yetmez.

### 3 • Sonucu yeniden hesaplayın

Depo kökünde aşağıdaki komutu çalıştırın. Betik kayıtlı verilerden grafiklerin dayandığı ölçütleri yeniden hesaplar. Çıktıda %96,53 değerini doğrulamak için 1 ≤ t ≤ 2 aralığındaki hata kareleri toplamını 15 saniyelik toplamla karşılaştırın.

`python thesis/ornek.py`

Model düzeyindeki 60 gereksinimin 53’ü uygulanan kontrolleri geçti. Üç gereksinim için kısmi kanıt var, dördü açık. Bağımsız koruma, valf konumu ve hedef işlemci zamanlaması için ek deney gerekir. Bu sayılar donanım güvenilirliğini veya sertifikasyon uygunluğunu göstermez.

### Türkçe kaynaklar ve deney verileri

İlk iki yayın model öngörülü kontrol ve öngörü ufku, üçüncü yayın ise bozucu giriş gözlemcisi ve gürbüzlük terimleri için kullanıldı. Sayısal sonuçlar TG200 benzetimlerine aittir.

[1] S. Muter (2010). [Model Öngörülü Kontrolün Farklı Nonlineer Proses Modelleri ile Sınanması](https://polen.itu.edu.tr/entities/publication/a48f8bea-32d5-4431-8e11-d40da057ff3f). İTÜ, Fen Bilimleri Enstitüsü, yüksek lisans tezi.

[2] M. E. Çimen ve diğerleri (2021). [Lorenz Kaotik Sisteminin Doğrusal Geri Beslemeli, Yüksek Kazanç, Yüksek Frekans ve Model Öngörülü Kontrol ile Denetlenmesi](https://dergipark.org.tr/tr/download/article-file/1329659#page=5). APJES, 9(2), 314–323. DOI 10.21541/apjes.805998.

[3] H. F. Ertuğrul, K. Erkan ve H. Üvet (2016). [4-kutuplu karma elektromıknatısın 3 serbestlik derecesinde manyetik yastıklama kontrolü](https://dergipark.org.tr/tr/download/article-file/225411). Gazi Üniversitesi Mühendislik Mimarlık Fakültesi Dergisi, 31(3), 631–643. DOI 10.17341/gummfd.48525.

[TG200 karşılaştırması](../controllers200/six_summary.csv) · [Zorlama kaydı](../controllers200/stress_MPC.csv) · [Blok eşleştirmeleri](../assurance/model_trace.csv) · [Doğrulama](../assurance/model.csv) · [Örnek hesap](ornek.py)
