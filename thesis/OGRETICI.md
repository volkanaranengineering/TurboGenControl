# TG200’de model öngörülü hız kontrolü

[PDF sürümü](TG200-Ogretici.pdf) · [Simulink modeli](../controllers200/TG200_MPC.slx) · [Deney kaydı](../controllers200/stress_MPC.csv)

## 1. Yük artarken mil hızı neden geride kalır?

TG200’de türbin ve jeneratör aynı mile bağlıdır. Elektrik yükü artınca jeneratörün milden çektiği güç artar. Aynı anda milin hızlanması istenirse türbinin hem ek yükü karşılaması hem de dönel kütleye enerji kazandırması gerekir. Yakıt debisinin ne kadar artırılabileceğini ise kompresör ve yanma odasının çalışma koşulları belirler.

### Özet

Bu öğreticide 200 kW gücündeki TG200 benzetimi üzerinden bir yakıt komutunun nasıl hesaplandığını, neden sınırlandığını ve sonucunun nasıl sınandığını inceleyeceğiz. Zorlama çevriminde en büyük hız açığı 1.433,49 dev/dak’tır. Hata kareleri toplamının %96,53’ü 1 ile 2. saniyeler arasında oluşur. Bu yüzden önce bu aralığı incelemek, tek bir ortalamaya bakmaktan daha açıklayıcıdır.

![Şekil 1. Zorlama çevriminin ilk üç saniyesinde referans ve mil hızı.](hiz.svg)

### Şekli okuyalım

Referans 1,0 ile 1,5 s arasında 43.000’den 45.000 dev/dak’a yükselirken yük 150’den 170 kW’a çıkar. Rampanın sonunda mil hızı 43.566,51 dev/dak’tır. Referans artık sabittir, fakat mil hızlanmayı sürdürür. Açığın en büyük olduğu anı açıklamak için yakıt komutunu, valften geçen debiyi ve sınırları birlikte izlemek gerekir.

Bu çalışma arşivlenmiş [zorlama çevrimini](../controllers200/stress_MPC.csv) kullanır. Yeni Simulink modelinin sonuçlarıyla karşılaştırma için 19. bölümdeki betikleri çalıştırabilirsiniz.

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

## 6. Denklemler modelde nerede?

Önce TG200_MPC modelindeki MPC alt sistemini açın. Üst sırada soldan sağa ölçümler, öngörü, eniyileme, yakıt sınırlama ve valf dinamiği yer alır. Alttaki iki kol integral düzeltmesini ve geçerlilik kararını üretir. N ile başlayan numaralar bu sürümdeki Simulink blok kimlikleridir. PDF’de görüntülere tıklayarak özgün boyutlarında inceleyebilirsiniz.

![Şekil 4. TG200_MPC/MPC • İki sürekli durum ve geri besleme yolları.](../assurance/model_views/MPC.png)

### D01 • Her hesap anındaki başlangıç koşulları

`f(0) = f₀,     b(0) = 0,     f(t) = f₀ + ∫₀ᵗ f′(s) ds,     b(t) = ∫₀ᵗ b′(s) ds`

Metered (N11) valften geçen debiyi, Integral (N12) integral düzeltmesini saklar. İkisi de Optimizer girişine döner. Yakıt çıkışına (N13) giden büyüklük f’dir. Seçilen komut ise tanılama vektörünün dördüncü elemanıdır. Böylece valf gecikmesi, eniyileyicinin bir sonraki hesabına yansır.

### Bir kimliği modelde bulma

MATLAB’da depo kökünden sırasıyla aşağıdaki komutları çalıştırın. Son komut denge debisini hesaplayan bloğu vurgular. Başka bir blok için 36 yerine o bloğun numarasını yazın.

`addpath(fullfile(pwd,'controllers200'))`

`open_system('TG200_MPC'); open_system('TG200_MPC/MPC')`

`hilite_system(Simulink.ID.getHandle('TG200_MPC:36'))`

> BLK-01 ve BLK-02 • TB-01 envanterde kök dahil 200 blok, TB-02 iki integratör arar. MPC-01’deki on elemanlı durum vektörü eski MATLAB başvuru modeline aittir. İki etkin durumun ilk değerleri ayrıca sınanır.

[Blok envanteri](../assurance/model_views/blocks.tsv) · [Modelin kurulması](../controllers200/build_native.m#L7) · [Doğrudan deneyler](../assurance/native_tests.csv)

## 7. Ölçekleme ve denge debisi

Bir çalışma noktası çevresinde yakıt debisini yük ve hızın ikinci dereceden bir fonksiyonuyla yaklaşık olarak ifade edelim. Sabit ve iki doğrusal terime iki kare ve bir çapraz terim eklenir. Katsayılar bu alt sisteme önceden belirlenmiş olarak gelir.

![Şekil 5. Schedule • Referans ve ölçüm farklı hesap yollarından geçer.](../assurance/model_views/Schedule.png)

### D02 • Girişler ve boyutsuz değişkenler

`n = n(algılayıcı) + η,     e = r − n,     u = (P̂ − P₀)/ΔP,     v = (r − n₀)/Δn`

Time (N16), Noise (N17) ve Load (N18) tablolarını sürer. Sensed (N19) gürültüyü ekler. Error (N20) farkı alır. U (N29) ile V (N23) ölçeklenmiş yük ve referansı üretir. C tırmanış, H zorlama profilidir. İkinci bölümdeki ölçekler profile göre sabittir.

### D03 • İkinci dereceden yaklaşım ve yerel katsayılar

`φ = [1, u, v, u², uv, v²]ᵀ,     F = cᵀφ,     ζ = sat[(n − n₀)/Δn, −1, 1]`

`g = g₀ + g₁ζ,     a = a₀ + a₁ζ`

N30–N32 çarpımları oluşturur. Basis (N34) terimleri yukarıdaki sırayla birleştirir. Trim (N36), Fit (N35) ile iç çarpımı alır. Schedule z (N26) yalnızca ζ’yı kırpar. N37–N42 eğim ve sabit terimleri birleştirir. Ölçülen hızı kırpmak, hata hesabını da değiştirirdi.

> HLR-04 • MPC-02–04 ve BLK-03 için TB-03, C’de 81 ve H’de 12.001 anda beş çıkışı karşılaştırır. Gürültü tablosunun son aralığı dahil 32.001 nokta ayrıca sınanır.

[Schedule kaynağı](../controllers200/build_native.m#L21) · [Tarama sonuçları](../assurance/native_boundaries.csv)

## 8. Sürekli modelin çözümü

Hesap anını yerel zamanın başlangıcı seçelim. Gelecekteki zamanı s, öngörü noktasını h ile gösterelim. F, b, g, a ve r bu kısa aralık için sabittir. x hız sapması, z debi sapmasıdır. Başlangıçta x₀ = −e ve z₀ = f − F − b olur.

### D04 • Valf denklemini çözme

`τ z′ + z = δ     →     d[exp(s/τ) z]/ds = exp(s/τ) δ/τ`

`z(s) = δ + (z₀ − δ) exp(−s/τ)`

İlk denklemde her iki tarafı τ’ya bölüp exp(s/τ) ile çarptık. Sıfırdan s’ye kadar integral alınca ikinci eşitlik elde edilir. δ sabit tutulduğu için integralin dışına çıkar. Öngörü sırasında valf hız sınırı ihmal edilir. Bu sınır uygulama yolunda ayrıca işlenir.

### D05 • Hız denklemini çözme

`x′ − a x = g z     →     d[exp(−as) x]/ds = g exp(−as) z(s)`

`x(h) = exp(ah) x₀ + g ∫₀ʰ exp[a(h − s)] z(s) ds`

z(s) yerine D04’ü koyunca sabit δ terimi L ile, sönümlü (z₀ − δ) terimi B ile çarpılır. Böylece gelecekteki valf durumlarını tek tek tümlemeden on hız öngörüsü hesaplanabilir.

![Şekil 6. Horizon • On elemanlı zaman vektöründen üstel terimlere.](../assurance/model_views/Horizon.png)

`hᵢ = 0,005 i s,     Eᵢ = exp(a hᵢ),     Dᵢ = exp(−hᵢ/τ),     i = 1,…,10`

Times (N49) ile Drift (N48) çarpılır. N51 büyüme çarpanı E’yi, N54 sönüm çarpanı D’yi verir. N53, a + 1/τ değerini oluşturur. N56 ve N57 bir sonraki iki bölümde kullanılacak payları hesaplar.

[MPC-05 ve MPC-06](../assurance/mpc.md) · [Horizon kaynağı](../controllers200/build_native.m#L52)

## 9. Sabit girişin etkisi ve L katsayısı

D05’te önce sabit girişin hız üzerindeki etkisini ayıralım. w = h − s dönüşümünde dw = −ds olur. Sınırların yer değiştirmesi eksi işaretini götürür.

`D06     L(h) = ∫₀ʰ exp[a(h − s)] ds = ∫₀ʰ exp(aw) dw = [exp(ah) − 1]/a`

Son bölüm yalnızca a sıfırdan farklıysa doğrudan kullanılabilir. a = 0 için ilk integralin içi 1’dir. Dolayısıyla L = h olur. Çok küçük a değerlerinde birbirine yakın iki sayının farkını almak anlamlı basamak kaybına yol açabilir.

![Şekil 7. Horizon / Kernel L • Bölüm ve kuvvet serisi arasında seçim.](../assurance/model_views/Kernel_L.png)

### D07 • Sıfır çevresinde seri açılımı

`exp(ξ) = 1 + ξ + ξ²/2 + ξ³/6 + …,     ξ = ah`

`L ≈ h [1 + ξ/2 + ξ²/6]                  |a| < 0,001 s⁻¹`

N64 eşiği denetler. Normal yolda N67, N56’dan gelen payı a’ya böler. Küçük değerlerde Divisor (N66) kullanılmayan bölme yoluna 1 verir. N69–N74 seri terimlerini toplar, N75 ve N76 toplamı h ile çarpar. Select (N77) kullanılacak sonucu seçer. Eşikte normal yol geçerlidir.

> Sayısal denetim • a = 0 ve h = 50 ms için L = 0,05 s olmalıdır. En büyük h için seri kolunda |ξ| < 0,00005’tir. İlk atılan terim hξ³/24 mertebesindedir.

[MPC-07](../assurance/mpc.md) · [TB-04](../assurance/block-tests.md) · [Çekirdek hesabı](../controllers200/build_native.m#L60)

## 10. Valf gecikmesinin etkisi ve B katsayısı

D04’teki sönümlü terimi D05’e yerleştirelim. k = a + 1/τ tanımıyla, s’ye bağlı iki üstel çarpanın çarpımı tek bir üstel fonksiyona dönüşür.

`D08     B(h) = exp(ah) ∫₀ʰ exp(−ks) ds = exp(ah) [1 − exp(−kh)]/k`

`B = (E − D)/k = D [exp(kh) − 1]/k`

İlk biçim normal bölme koluna, ikinci biçim ise küçük k değerlerindeki seri hesabına uygundur. k = 0 olduğunda integral içindeki ifade 1’dir. Bu kez dışarıdaki exp(ah) çarpanı nedeniyle sonuç h exp(−h/τ) olur.

![Şekil 8. Horizon / Kernel B • N94, L kolundan farklı olarak sönümü de içerir.](../assurance/model_views/Kernel_B.png)

### D09 • Çakışan kutuplar

`B ≈ h D [1 + kh/2 + (kh)²/6]          |k| < 0,001 s⁻¹`

N83 bu kez a yerine k’yı sınar. N85 ve N86 güvenli bölme yoludur. N88–N93 seri toplamını üretir. N94 hD çarpanını sağlar ve N95’ten gelen sonuç N96’da seçilir. Örneğin τ = 0,03 s, a = −1/τ ve h = 0,03 s için B = 0,03/exp(1) ≈ 0,0110364 s bulunur.

> BLK-04 • TB-04 her profilde iki tekillik çevresinde toplam 18 katsayı dener. Her katsayı için E, L ve B’nin onar değeri hesaplanır. Sayısal integral ile karşılaştırılan 540 değerde en büyük mutlak fark yaklaşık 1,06 × 10⁻¹³’tür.

[Deney girdileri](../assurance/native_boundaries.m#L29) · [Horizon sonuçları](../assurance/native_boundaries.csv)

## 11. Serbest yanıt ve en iyi düzeltme

D05’teki integralin sabit ve sönümlü kısımlarını toplayıp δ katsayısını ayıralım. Her satır on öngörü noktasının tamamına uygulanır.

`D10     x = −E e + g [Lδ + B(z₀ − δ)] = y + Sδ`

`y = g B (f − F − b) − E e,          S = g (L − B)`

![Şekil 9. Optimizer • Solda iki vektör, sağda tek bir debi komutu oluşur.](../assurance/model_views/Optimizer.png)

Window (N109) ve Sensitivity (N110) S’yi oluşturur. Residual (N112) başlangıç sapması z₀’ı verir. N113 ve N114 bunun valf gecikmesinden gelen katkısını hesaplar. Free response (N115), Free speed (N111) değerini çıkarır.

### D11 • Maliyetin türevi

`Jₘ = (y + Sδ)ᵀ(y + Sδ) + ρδ² = yᵀy + 2δ Sᵀy + δ²(SᵀS + ρ)`

`Jₘ′ = 2G + 2Qδ = 0,      G = Sᵀy,      Q = SᵀS + ρ,      δ* = −G/Q`

`D12     q = F + b − G/Q`

N116, türevin sabit teriminin yarısını verir. N117–N119 ikinci türevin yarısı olan Q’yu hesaplar. Q ≥ 10⁶ olduğundan en küçük değer tektir. Correction (N120) G/Q üretir. Request (N121) bu değeri çıkarır. İşareti iki kez ters çevirmek yakıt düzeltmesinin yönünü değiştirir.

> HLR-05 • MPC-08 ve MPC-09 hesabı tanımlar. BLK-05 için TB-05 sıfır hata, hızlanma ve yavaşlama durumlarında q ile Q’yu sınar. Maliyetin sabit yᵀy terimini modelde hesaplamak gerekmez.

[Optimizer kaynağı](../controllers200/build_native.m#L80) · [Doğrudan ölçümler](denklem_deneyi.csv)

## 12. Kısıtlı çözüm ve yakıt sınırları

Neden önce serbest çözüm bulunup sonra sınırlandırılabiliyor? D11’de tam kareye geçince Jₘ = Q(δ − δ*)² + sabit elde edilir. Q pozitiftir. Komut F + b + δ olduğundan uygun aralıkta q’ya en yakın nokta aynı maliyeti en aza indirir.

![Şekil 10. Protection • Üst sınırların seçimi ve uygun aralık denetimi.](../assurance/model_views/Protection.png)

### D13 • Tablodan iki ayrı sınır okuma

`λ = (n − nⱼ)/(nⱼ₊₁ − nⱼ),      qₖ = (1 − λ) cₖ,ⱼ + λ cₖ,ⱼ₊₁`

Burada j alt düğümü, k ise pompaj veya sıcaklık sütununu gösterir. H profilinde 42.660–45.540 dev/dak aralığında 90 dev/dak aralıklı 33 düğüm vardır. N130 ve N131 aynı hızdan farklı sınırlar üretir. Son düğümde son aralığın λ = 1 değeri kullanılır. C profilinde her sütun sabittir.

### D14 • Uygun aralığa izdüşüm

`U = min(fₘₐₓ, qₚ, qₜ),     U ≥ fₘᵢₙ ise qₛ = maks(fₘᵢₙ, min(q, U))`

N134 üst sınırı belirler. N135 ve N136 sırasıyla üst ve alt sınırı uygular. Feasible (N137) koşulu sağlanmazsa sonuç reddedilir. Bu çözüm anlık sabit debi sınırları için geçerlidir. Gelecekteki sıcaklık ve pompaj marjı doğrudan eniyileme kısıtı olarak çözülmez.

> HLR-06 • MPC-10, MPC-11 ve MPC-13 için BLK-06 taraması her profilde 65 hız ve yedi komut içerir. TB-06’da her iki sınırın tam üzerindeki komutlar da sınanır. H profilinde en büyük mutlak fark 6,94 × 10⁻¹⁸ lbm/s’dir.

[Protection kaynağı](../controllers200/build_native.m#L94) · [TB-06 sonuçları](../assurance/native_boundaries.csv)

## 13. Valf gecikmesi ve değişim hızı

Öngörüdeki τ, modelin valf hakkında yaptığı varsayımdır. Benzetilen valfin zaman sabiti τᵥ ayrı bir parametredir. Bu ayrım sayesinde V3 deneyinde öngörü modelini değiştirmeden valfi yavaşlatabiliriz.

![Şekil 11. Valve • Debi farkı, serbest eğim ve gerçekleşmeyen komut.](../assurance/model_views/Valve.png)

### D15 • Komuttan debi türevine

`m = (qₛ − f)/τᵥ,      f′ = maks(−R, min(m, R))`

Tracking (N145) debi farkını, Slope (N146) saniye başına debi değişimini hesaplar. Rate limit (N147) her iki yönde sınırlar. N194 izin verirse N11 türevi tümleyerek valften geçen debiyi üretir. R’nin birimi lbm/s² olduğundan komut aralığıyla aynı birimde karşılaştırılamaz.

### D16 • İntegral düzeltmesine geri beslenen fark

`ℓ = q − f − τᵥ f′ = (q − qₛ) + τᵥ (m − f′)`

Realized (N148), τᵥ f′ çarpımını hesaplar. Unrealized (N149) bunu ve f’yi ham komuttan çıkarır. İlk parantez debi sınırının, ikinci terim değişim hızı sınırının payıdır. Valf gecikmeli olsa bile iki sınırlayıcı da etkisizse ℓ sıfır olur.

### Çözümlü örnek

τᵥ = 0,03 s ve qₛ − f = 0,003 lbm/s için m = 0,1 lbm/s² bulunur. R = 1/15 lbm/s² olduğundan f′ = 1/15 lbm/s² olur. Ham komut qₛ’ye eşitse bile ℓ = 0,001 lbm/s kalır. τᵥ = 0,06 s yapılırsa m = 0,05 lbm/s² olur ve ℓ sıfıra iner.

> SYS-07 → HLR-07 • MPC-14 ve BLK-07 için TB-07, iki profilde 30 ve 60 ms zaman sabitlerini ayrı ayrı sınar. Her koşulda yedi eğim denenir. TS-07 ayrıca kapalı çevrimdeki debi kaydını denetler.

[Valve kaynağı](../controllers200/build_native.m#L107) · [TB-07 girdileri](../assurance/native_boundaries.m#L24)

## 14. İntegral yığılmasını önleme

İzleme hatası sürerken yakıt artırılamıyorsa integral terimi büyümeye devam edebilir. Sınır kalktığında birikmiş düzeltme aşımı büyütür. TG200’de iki profil için farklı kurallar uygulanır.

![Şekil 12. Bias • Geri hesaplama ve koşullu integral yolları.](../assurance/model_views/Bias.png)

### D17 • Tırmanışta geri hesaplama

`w = 0,00020 e,      b′ = w − 10 ℓ`

N155 hata katkısını, N156 gerçekleşmeyen komutun geri beslemesini hesaplar. Climb (N157) farkı alır. Örneğin e = 100 dev/dak ve ℓ = 0,003 lbm/s iken b′ = 0,020 − 0,030 = −0,010 lbm/s² olur. Hata pozitif olsa da birikmiş düzeltme azalır.

### D18 • Zorlamada koşullu integral

`K = (|ℓ| > 10⁻¹⁰) VE [işaret(ℓ) = işaret(w)]`

`K doğruysa b′ = 0,     diğer durumlarda b′ = w`

N158–N160 ölü bölgeyi, N161–N163 yönü denetler. N164 iki koşulu birleştirir. Hot (N166) türevi, Mode (N168) profil kuralını seçer. Geçerli sonuç N195 üzerinden N12’ye ulaşır. Yukarıdaki örnekte H profili için b′ = 0 olur. Hata −100 dev/dak’a dönerse integral çözülmeye başlar.

> HLR-08 • MPC-15 ve MPC-16 için TB-08, üç hata değeri ile yedi ℓ değerini çaprazlar. |ℓ| tam 10⁻¹⁰ lbm/s iken integral sürer. Eşik %1 aşılır ve işaretler aynıysa integral durur. Her profilin 21 karşılaştırmasında da fark sıfırdır.

[Bias kaynağı](../controllers200/build_native.m#L113) · [BLK-08 ölçümleri](../assurance/native_boundaries.csv)

## 15. Geçersiz hesabın reddedilmesi

Tabloya güvenli bir indis vermek ve yakıt komutuna izin vermek farklı kararlardır. Örneğin hız NaN olduğunda N126–N129 tabloya sonlu bir değer verir. Geçerlilik hesabı özgün hız ölçümünü incelemeyi sürdürür.

![Şekil 13. Validity • İzin için dört koşulun birlikte sağlanması gerekir.](../assurance/model_views/Validity.png)

### D19 • Geçerlilik koşulu

`A = C profili VEYA (42.660 ≤ n ≤ 45.540)`

`V = A VE (Q ≥ 10⁶) VE (U ≥ fₘᵢₙ) VE sonlu(n, q, Q, m, b′, ℓ)`

N179–N183 çalışma aralığını, N185 maliyet eğriliğini denetler. N186–N190 sayısal değerleri kontrol eder. N137’den gelen uygunluk bilgisiyle birlikte Accept (N191) sonucu üretir. Parametre hazırlığında BLK-09 ayrıca kalibrasyon ve zaman sabitlerini sınar.

### D20 • Durumları ve çıkışı koruma

`V yanlışsa (f′, b′, tanılama komutu) = (0, 0, NaN)`

Şekil 4’teki N194 ve N195 iki integratörü durdurur. N197 tanılama komutunu geçersiz kılar. N198 sırasıyla ham komutu, pompaj sınırını, sıcaklık sınırını ve izin verilen komutu birleştirir. Valf durumunun tutulması fiziksel yakıt kesme işlemi değildir.

> SYS-11 → HLR-09 • MPC-12 ve MPC-18 için TB-10 ile TB-11’de NaN hız, sonsuz referans, taşma ve tablo dışı hız reddedilir. İki uç hız kabul edilir. Kilitli koruma isteği ayrı MATLAB alıcısında sınanır.

[Validity kaynağı](../controllers200/build_native.m#L127) · [Hata enjeksiyonu](../assurance/native_tests.csv) · [Alıcı deneyleri](../assurance/frames.csv)

## 16. Uygulama • 41 bloktan 140 değer

Bu bölümde H kalibrasyonuyla tek bir hesap anını inceliyoruz. Girişler öğretim amacıyla seçilmiştir. Dördüncü bölümdeki 1,675 s kaydından farklı bir çalışma noktasıdır. Deney SLX dosyasını bellekte açar, geçici ölçüm uçları bağlar ve modeli kaydetmeden kapatır.

### Deneyi çalıştırma

MATLAB R2018b ve Simulink ile depo kökünde temiz bir oturum açın. Aşağıdaki komutlar thesis/denklem_deneyi.csv dosyasını yeniden üretir. Bu deneyde gaz yolu modeli çalıştırılmaz.

`addpath(fullfile(pwd,'thesis'))`

`denklem_deneyi`

### İlk hesap anını elle izleme

r = 44.200, n = 43.800 ve n₀ = 44.000 dev/dak, yük 150 kW’tır. N20’de e = 400, N29’da u = −1, N23’te v = 0,2, N26’da ζ = −0,2 bulunur. N36’da F = 0,03555428 lbm/s, N11’de f = 0,03565291 lbm/s ve N12’de b = 0’dır.

`N41  g = 212.959,366       N42  a = 0,05834347 s⁻¹       h₁₀ = 0,05 s`

`N51  E₁₀ = 1,00292143      N77  L₁₀ = 0,05007300 s      N96  B₁₀ = 0,02437870 s`

`N110  S₁₀ = 5.471,84088                  N115  y₁₀ = −400,65654 dev/dak`

On noktanın iç çarpımları G = −9.317.964,67 ve Q = 86.598.555,53 verir. N120’de G/Q = −0,10759954 olduğundan N121’de q = 0,14315382 lbm/s elde edilir. N136 komutu 0,04806695 lbm/s’ye düşürür. N147’de eğim 0,06666667 lbm/s² ile sınırlanır. N164 integral artışını durdurur. N191 komutu geçerli sayar.

### Karşılaştırmanın bağımsızlığı

Başvuru hesabı L ve B’yi sayısal integralle bulur. Düzeltmeyi hesaplarken S sütununa √ρ, −y sütununa sıfır ekler ve bu artırılmış sistemin en küçük kareler çözümünü alır. Kalibrasyon iki yolda ortaktır. Her eleman için mutlak fark, 10⁻¹⁰ + 10⁻⁹ |başvuru| değerine bölünür. Oran en çok 1 olmalıdır.

> Sonuç • 41 ölçüm ucundaki 140 skaler karşılaştırmada en büyük oran 0,002614’ten küçüktür. CSV’de SID sütunu bloğu, element sütunu vektördeki sırayı verir. Bu ek deney tek çalışma noktasındaki hesabı doğrular.

[MATLAB deneyi](denklem_deneyi.m) · [140 karşılaştırma](denklem_deneyi.csv) · [Denklem dizini](denklem_izi.csv)

## 17. Gereksinimden kapalı çevrime

SYS sistem gereksinimini, HLR üst düzey yazılım gereksinimini gösterir. MPC ayrıntılı hesap kuralıdır. BLK, Simulink uygulamasına özgü gereksinimi belirtir. MPC ve BLK kayıtları aynı HLR altında birbirini tamamlayabilir. TS, TH, TM ve TB bu dört düzeyin deney kodlarıdır.

![Şekil 14. TG200_Refined • Deney sırasında belleğe bağlanan MPC ve kayıt yolları.](../assurance/model_views/loop.png)

### İleri iz • SYS-03’ten D12’ye

SYS-03, H çevriminde RMSE ≤ 260, en büyük mutlak hata ≤ 1.500 ve son mutlak hata ≤ 1 dev/dak ister. HLR-04 denge debisini, HLR-05 yakıt düzeltmesini tanımlar. HLR-05 altında MPC-09 ve BLK-05 için N116–N121 yolunu izleyin. TM-09 ve TB-05 yerel hesabı, TS-03 ise tüm çevrimin yanıtını sınar.

### Geri iz • Bir kayıttan gereksinime

791 referansı, 792 mil hızını, 793 yakıtı kaydeder. 824 denetleyici alt sistemidir. 1024 ve 1025 tanılama vektörünü ve geçerlilik bilgisini kaydeder. model.csv içinde 9 numaralı satırda sırasıyla 252,439, 1.433,492 ve 0,172 dev/dak elde edilir. Üç ölçüt de sağlanır.

> Bağlantı • install_native, deneyi bellekte kurar. Diskteki ana modeli tek başına açmak özgün denetleyiciyi gösterir. N öneki yalnızca TG200_MPC kimliklerinde kullanılır.

[Bağlantı betiği](../controllers200/install_native.m) · [60 gereksinim](../assurance/model_trace.csv) · [TS-03](../assurance/system-tests.md)

## 18. Sıcaklık sınırının izini sürme

SYS-06, C, V1–V8 ve H koşullarının ilk ve son örnekleri dahil her kayıtta T₄ ≤ 1.350 K ister. Yakıt komutunun uygun seçilmesiyle sıcaklık ölçütünün sağlanması iki ayrı deneyle gösterilir.

![Şekil 15. Engine • Kompresör (638) ve yanma odası (637) üzerindeki ölçüm yolları.](../assurance/model_views/engine.png)

### 1 • Komutu inceleyin

SYS-06 → HLR-06 yolunda MPC-11 sınır tablolarını, MPC-13 izin verilen aralığı tanımlar. D13 ve D14 için Şekil 10’daki N130, N131, N134–N137 bloklarını bulun. BLK-06’nın TB-06 kaydında Projection satırlarını seçin. Her profilde 455 giriş için üçer çıkış karşılaştırılır.

### 2 • Yanma odası çıkışını denetleyin

TS-06 için Outputs alt sistemindeki 662 numaralı kayıt bloğu s4 istasyonunu verir. Toplam sıcaklığın Rankine değerini 1,8’e bölün. T4_K sütununda dönüşüm zaten yapılmıştır. H kaydında en yüksek değer 1.343,8165 K’dir. Sınıra kalan fark 6,1835 K’dir. On koşulda hot_count toplamı sıfırdır.

### 3 • Aynı hesabı pompaj için yineleyin

SYS-05 için 638 numaralı kompresör ve 660 ile 666 numaralı kayıt yollarını izleyin. Bölüm 5’teki marjı iki eğriyle ayrı ayrı hesaplayın. N130 bir debi üst sınırı üretir. Benzetimdeki marjın hesabı deney sonrasında yapılır.

[Çıkış görüntüsü](../assurance/model_views/outputs.png) · [Puanlama kodu](../assurance/score_model.m) · [Sistem ölçütleri](../assurance/system.md)

## 19. Doğrulama deneylerini yineleme

Deneyleri çalışma kopyasında yürütün. Sonuç üreten betikler aynı adlı kayıtları yeniler. Herhangi bir karşılaştırma başarısızsa önce kullanılan model, profil, birim ve dizinleri kaydedin. Başarısız sonucu incelemeden kabul eşiklerini değiştirmeyin.

### A • Kayıtlı verileri denetleme

Depo kökünde Python 3 ile aşağıdaki komutları çalıştırın. İlk betik zorlama çevriminin yedi ölçütünü, ikincisi gereksinim bağlantılarını ve önceki sürümle karşılaştırmayı denetler.

`python thesis/ornek.py`

`python assurance/check.py`

### B • Blok ve hata enjeksiyonu deneyleri

MATLAB’da assurance dizinini yola ekleyin. Betikleri aşağıdaki sırayla çalıştırın. İlk ikisi SLX ve kopyalanan alt sistemleri, son ikisi başvuru hesabı ile ayrı komut alıcısını sınar.

`addpath(fullfile(pwd,'assurance'))`

`native_tests; native_boundaries; component_tests; frame_tests`

Beklenen kayıt sayıları sırasıyla 41, 13, 78 ve 147’dir. 16. bölümdeki 41 ölçüm ucu farklı bir deneydir. NaN hız denemesinde passed = 1 ve valid = 0 beklenir. Geçersiz girdinin reddi bu deneyin başarı koşuludur.

### C • Kapalı çevrimi iki kez çalıştırma

T-MATS kurulumu tamamlandıktan sonra iki temiz MATLAB oturumunda assurance dizinini yola ekleyin. Her birinde aşağıdaki ilk komutu çalıştırın. İki ayrı çıktı yolunu folderA ve folderB olarak tanımlayıp ikinci komutu çalıştırın.

`folder = run_model`

`score_model(folderA,folderB)`

Her seri 150.010 örnek içerir. Tekrarlar aynı olmalıdır. TB-12 için RMSE, tepe hata, en düşük nominal marj ve en yüksek sıcaklığı ikinci sürümle karşılaştırın. Her fark kendi biriminde en çok 10⁻⁶ olmalıdır. Bu ölçütler her ara değerin özdeş olduğu anlamına gelmez.

[Kurulum](../REPRODUCE.md) · [Yürütme sırası](../assurance/verification.md) · [Önceki sürüm](../assurance/v2/model.csv) · [Kayıtlar](../assurance/runs.txt)

## 20. Geçerleme ve kanıtın sınırları

Doğrulamada uygulamanın yazılı gereksinimleri karşılayıp karşılamadığını sorgularız. Geçerlemede ise modelin, gereksinimlerin ve sınırların amaçlanan kullanım için yeterli olup olmadığını araştırırız. Bu iki soruyu aynı başarım tablosuyla yanıtlamak mümkün değildir.

### Eldeki benzetim kanıtı

TS-02’de C çevrimi için RMSE ve tepe hata sınırları 0,20 ve 0,50 dev/dak’tır. Sonuçlar 0,1299 ve 0,3131 dev/dak’tır. TS-04 her değişim deneyinde tam kayıt RMSE’sini, tepe hatayı ve ilk iki saniyeden sonraki RMSE’yi ayrı değerlendirir. Sekiz koşulun en büyük değerleri 2,458, 34,979 ve 0,548 dev/dak’tır. Eşikler sırasıyla 2,6, 36 ve 0,60 dev/dak’tır.

SYS-08 ile ilişkili HLR-12 altında MPC-17 ve MPC-19 etkinlik ile sınır aşımını ayırır. Ham komut daha düşük üst sınırı 10⁻⁹ lbm/s’den fazla aşarsa ilgili sınırlayıcı etkin sayılır. Sınırlar eşitse ikisine de süre yazılmaz. Süre için son örnek dışarıda bırakılır, ihlal denetiminde son örnek de incelenir.

### Örnek düzeyinde karşılaştırma

V6 gürültü deneyinin son anında eski MATLAB uyarlayıcısı son gürültü örneğini kullanmamıştı. Dört özet ölçüt geçmesine karşın T₄ farkı 0,822 K idi. Yalnızca indis düzeltildiğinde en büyük sıcaklık farkı 5 × 10⁻¹¹ K’nin altına indi. Bu yüzden özet ölçütlerin yanında son örnek ve ara değerler de incelenir.

### Hata kaynağını ayırma

Örneğin T₄ sınırı aşılırsa önce 1024 kaydındaki dört komutu ve 1025 geçerlilik işaretini aynı örnekte okuyun. D14 yanlışsa tablo, birim ve seçim sırasını inceleyin. D14 doğruysa 793 kaydındaki valften geçen debinin gecikmesini ve eğimini D15 ile karşılaştırın. Bunlar da uyuşuyorsa gaz yolu modelinin ve debi sınırı kalibrasyonunun geçerliliğini araştırın.

### Geçerleme için önerilen sıra

1. Kalibrasyonda kullanılmamış tezgâh ölçümlerini ayırın. Hız, yük, gerçek valf konumu, yakıt debisi ve sıcaklık kayıtlarını ortak zaman eksenine taşıyın. Ölçüm belirsizliklerini ve kabul ölçütlerini karşılaştırmadan önce belirleyin.

2. Kompresör sınırını ölçülmüş haritayla karşılaştırın. Aynı hız ve yük geçmişi için sıcaklık gecikmesini, aşımı ve marjı inceleyin. Nominal ve alternatif eğri arasındaki uyuşmazlığın kaynağını araştırın.

3. Hedef işlemcide yürütme süresini ve bağımsız koruma yolunu donanım içeren çevrim deneylerinde sınayın. Bu üç adım henüz uygulanmamıştır.

[Örnek karşılaştırması](../assurance/native_replay.csv) · [V6 incelemesi](../assurance/endpoint.csv) · [FMECA](../assurance/fmeca.md) · [FTA](../assurance/fta.md)

## 21. Bulgular ve açık gereksinimler

Yeni denklem deneyi, mevcut gereksinimlere ek kanıt sağlar. Gereksinim sayısı değişmemiştir. Altmış kaydın 53’ü uygulanan model kontrollerini geçti. Kalan yedi kayıt iki grupta değerlendirilir.

### Kısmi kanıt bulunan üç kayıt

HLR-01 için ilk değerler ve komut yetkilendirmesi ayrı ortamlarda sınandı. SYS-14 ve HLR-12 için tanılama işaretleri izlenebiliyor. Tüm alanların ortak zaman ve sıra numarasıyla aynı çerçevede teslimi henüz gösterilmedi.

### Açık dört kayıt

SYS-13 bağımsız fiziksel korumayı, SYS-15 ve HLR-14 gerçek valf konumunun komutla uyuşmasını, HLR-10 hedef işlemcide zamanlamayı kapsar. Bu işlevlere modelde doğrulanmamış blok kimlikleri atanmadı.

### Dizin nasıl okunur?

Denklem dizininde bir D kodu seçin. Blok kimliklerini ve tam yollarını inceleyin. Ardından ilgili gereksinimin deney kodunu ve kapsamını ana matriste bulun. D04 ve D05 gibi analitik ara adımların etkisi, kapalı biçimdeki sonuçları üreten bloklar üzerinden sınanır.

Örneğin D12 satırlarında N120 ve N121’den HLR-05’e, MPC-09 ile BLK-05’e ve TM-09 ile TB-05’e ulaşılır. MoC sütununda ANA analiz, UT birim deneyi, SIM benzetim, FI hata enjeksiyonu, REV teknik inceleme anlamına gelir. Bir yöntemin listelenmesi tek başına uygulandığını göstermez.

`python thesis/izle.py`

Bu komut 140 ölçümü yeniden karşılaştırır, blok yollarını envanterden okur ve 57 bağlantıyı içeren dizini günceller. Ölçülen SID sütunu boşsa ek deneyde o satırdaki hiçbir bloğa doğrudan ölçüm ucu bağlanmamıştır.

[Denklem dizini](denklem_izi.csv) · [Ana matris](../assurance/model_trace.csv) · [Doğrulama sonuçları](../assurance/evidence.md)

### Türkçe kaynaklar ve deney verileri

İlk iki yayın model öngörülü kontrol ve öngörü ufku, üçüncü yayın ise bozucu giriş gözlemcisi ve gürbüzlük terimleri için kullanıldı. Sayısal sonuçlar TG200 benzetimlerine aittir.

[1] S. Muter (2010). [Model Öngörülü Kontrolün Farklı Nonlineer Proses Modelleri ile Sınanması](https://polen.itu.edu.tr/entities/publication/a48f8bea-32d5-4431-8e11-d40da057ff3f). İTÜ, Fen Bilimleri Enstitüsü, yüksek lisans tezi.

[2] M. E. Çimen ve diğerleri (2021). [Lorenz Kaotik Sisteminin Doğrusal Geri Beslemeli, Yüksek Kazanç, Yüksek Frekans ve Model Öngörülü Kontrol ile Denetlenmesi](https://dergipark.org.tr/tr/download/article-file/1329659#page=5). APJES, 9(2), 314–323. DOI 10.21541/apjes.805998.

[3] H. F. Ertuğrul, K. Erkan ve H. Üvet (2016). [4-kutuplu karma elektromıknatısın 3 serbestlik derecesinde manyetik yastıklama kontrolü](https://dergipark.org.tr/tr/download/article-file/225411). Gazi Üniversitesi Mühendislik Mimarlık Fakültesi Dergisi, 31(3), 631–643. DOI 10.17341/gummfd.48525.

[TG200 karşılaştırması](../controllers200/six_summary.csv) · [Zorlama kaydı](../controllers200/stress_MPC.csv) · [Blok eşleştirmeleri](../assurance/model_trace.csv) · [Doğrulama](../assurance/model.csv) · [Örnek hesap](ornek.py)
