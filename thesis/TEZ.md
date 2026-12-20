## TG200’de yakıt debisiyle mil hızı kontrolü

### 200 kW’lık bir türbojeneratörde referans izleme ve işletme sınırlarının korunması

Altı kontrolörün sekiz farklı sınama koşulunda ve seçilen üç kontrolörün yüksek irtifada hızlı ivmelenme sırasında incelendiği benzetim çalışması.

![TG200’de yakıt debisiyle mil hızı kontrolü](../figures/tr/recovery.png)

*Aynı yakıt debisi sınırları altında başlangıçtaki hız açıkları birbirine yakınken toparlanma davranışları farklıdır. Kırmızı çizgi 45.000 dev/dak’lık hız referansını gösterir. Zamanın başlangıcı zorlama deneyinin başlangıcıdır.*

## Özet

Değişen mil hızı referansını hangi kontrolör en küçük hatayla izler? Yanma odası çıkış sıcaklığı ve kompresörün pompaj marjı yakıt debisini sınırladığında bu sıralama nasıl değişir? Bu çalışmada altı kontrolör 40 saniyelik bir tırmanış kesitinde karşılaştırılmış, bunlardan üçü ayrıca 15 saniyelik bir ivmelenme deneyinde incelenmiştir. Tırmanış komutları ile başlangıç modeli için karşılaştırma verileri, 30 dakikalık sentetik bir görev profilinden alınmıştır.

Nominal tırmanışta kök ortalama kare hatanın (RMSE) en düşük değeri 0,1299 dev/dak’tır. Bu değer, yerel modeli mil hızına göre güncellenen doğrusal model öngörülü kontrol (MPC) ile elde edilmiştir. Sekiz deneyin her birinde tüm kayıt süresi için RMSE hesaplanmıştır. En kötü durum RMSE’sini 2,252 dev/dak ile ikinci dereceden ileri besleme, oransal-integral (PI) kontrol ve bozucu giriş gözlemcisini (DOB) bir araya getiren yapı en aza indirmiştir. Sekiz deneyde gözlenen en büyük mutlak hız hatası, kazançları mil hızına göre ayarlanan H∞ kontrolöründe en düşüktür (31,03 dev/dak). Altı tasarımın beşinde en büyük sapma, yakıtın alt ısıl değerindeki değişimin uygulandığı ilk 0,12 saniye içinde görülmüştür.

Hızlı ivmelenme sırasında her üç kontrolörde de yakıt debisini önce pompaj marjı, ardından yanma odası çıkış sıcaklığı sınırlamıştır. Nominal eğriye göre hesaplanan marj, varsayılan %15 alt sınırının üzerinde kalmış, sıcaklık 1.350 K’yi aşmamıştır. Alternatif kompresör eğrisine göre ise her üç tasarımda da marj 5,5 saniyeden uzun süre sınırın altında kalmıştır. Benzetimler yakıt seçicinin çalıştığını göstermektedir. Gerçek kompresörün pompaja karşı korunduğu henüz deneysel olarak doğrulanmamıştır.

### Sonuçların geçerlilik alanı

Kontrolör ayarlarının seçiminde ve başarım değerlendirmesinde aynı deterministik girişler kullanılmıştır. Deneylerde görülen iki sorun üzerine tasarımlar değiştirilmiştir. Sonuçlar incelenen uygulamalar ve başlangıç koşulları için geçerlidir. 0,001 dev/dak düzeyindeki farklar yalnızca sayısal sıralamayı gösterir. Bu farklardan gerçek donanım için bir belirsizlik aralığı çıkarılamaz.

### Tezin düzeni

Bölüm 1–3’te sistem, deney çevrimi ve kalibrasyon, Bölüm 4–6’da kontrol yasaları açıklanmıştır. Bölüm 7–9’da nominal koşullar ve parametre değişimleri, Bölüm 10–12’de ise koruma işlevleri ve tasarım tercihleri incelenmiştir. Eklerde veri kaynakları, çalışmayı yineleme adımları ve kaynakça yer almaktadır.

## 1   Sistem modeli ve güç dengesi

### 1.1   Tek milli yapı

TG200’ün iyileştirilmiş modelinde kompresör, yanma odası, soğutmalı türbin ve egzoz lülesi gaz yolunu oluşturur. Kompresör, türbin ve elektrik generatörü aynı mile bağlıdır. Bileşen modelleri ve çalışma noktalarının eşleştirilmesi için T-MATS altyapısı kullanılmıştır [1–3]. Bileşen haritaları ve EMTAT yaklaşımından yararlanılarak geliştirilen elektrik sistemi modeli [4] projeye özgüdür. Doğru akım (DA) barasının anma gerilimi 400 V’tur. 200 kW değeri elektriksel çıkış gücünü ifade eder. Türbin ayrıca kompresörün çektiği gücü ve sistem kayıplarını karşılamalıdır.

~~~text
ω = 2πN / 60                 J = 0,05438834 + 0,00672528 kg m²
J ω dω/dt = P_t − P_c − P_g − P_loss
dN/dt = (P_t − P_c − P_g − P_loss) / [J N (2π/60)²]
~~~

N mil hızını (dev/dak), J rotor ve generatörün toplam eylemsizlik momentini, P_g mil üzerinden generatöre aktarılan mekanik gücü gösterir. Güçler watt cinsindendir. Geçici olarak benimsenen kayıp modelinde x = N / 45.000 olmak üzere P_loss = 333,33 x² + 1.000 x³ W’tır. Mil hızını 44.000 dev/dak dolayında saniyede 4.000 dev/dak artırmak, gaz yolundaki yük değişimleri hesaba katılmadan bile yaklaşık 118 kW ek mil gücü gerektirir. Bu nedenle elektriksel yük anma değerinin altındayken de hızlı ivmelenme talebi yakıt sınırına ulaşabilir.

### 1.2   Gaz yolu

Başlangıçtaki sürekli rejim çözümünde kompresör haritasının Rline koordinatı, türbin genişleme oranı ve yakıt debisi hesaplanır. Çözümde türbinin düzeltilmiş debisi, lüle kütlesel debisi ve mil gücü için denge denklemlerinin artıkları sıfıra yaklaştırılır. Dinamik modelde mil hızı integrasyonla elde edilir ve akış denklemleri her adımda yeniden çözülür. Aşağıdaki entalpi denkliklerinde kütle ve enerji birimleri birbiriyle uyumludur.

~~~text
h₃ = h₂ + (h₃s − h₂) / η_c         m_b = (1 − β) m_air
h₄ = (m_b h₃ + f η_b LHV) / (m_b + f)
h_mix = (m_air h₃ + f η_b LHV) / (m_air + f)
~~~

Burada m kütlesel debiyi, β = 0,055 soğutma için ayrılan hava oranını gösterir. Yakıtın nominal alt ısıl değeri (LHV) 18.400 BTU/lbm’dir. Sıcaklık, entalpi ile yakıt-hava oranından hesaplanır. T4, soğutma havası karışmadan önceki yanma odası çıkış sıcaklığıdır. 1.350 K sınırının denetiminde karışım sıcaklığı kullanılırsa kullanılabilir sıcaklık payı gerçekte olduğundan büyük hesaplanır.

*İlgili dosyalar — TG200/cycle_400.m, shaft_loss_400.m, final_design.mat ve TG200_Refined.mdl. Ortak işlevlerin adlarında önceki tasarımdan kalan 400 eki korunmuştur.*

## 1.3   Elektriksel yükün mil hızına etkisi

Güç talebi hem elektriksel yük modeline hem de yakıt debisi hesabına girer. Yük atıldığında generatörün milden çektiği moment azalır. Yakıt debisi düşmeden önce rotor hızlanabilir. Yük alındığında ise ters yönde bir geçici rejim oluşur. Bara geriliminin dinamik olarak düzenlenmesi ve kablo kayıpları nedeniyle elektriksel güç talebiyle anlık mil gücü birbirinden farklıdır.

~~~text
P_g = T_g ω           P_ac = η_g(N,T_g) P_g
P_src = η_r P_ac      P_src = V I + R I²
I = 2 P_src / [V + √(V² + 4 R P_src)]
C dV/dt = I − I_load − I_brake
~~~

T_g generatörün çektiği momenti, η_g ve η_r generatör ve doğrultucu verimlerini, V bara gerilimini, C bara kapasitansını, R ise kablo direncini gösterir. Kablo akımı için pozitif kök, birbirine yakın terimlerin çıkarılmasından kaynaklanan sayısal hassasiyet kaybını önleyecek biçimde yazılmıştır. Elektrik sistemi modeli momenti sınırlar, akım ve gerilim kısıtlarını denetler ve gerilim çalışma düzeyinin altına düştüğünde yükü azaltır. Generatör ve doğrultucu için ayrı ayrı aşağıdaki toplu parametreli ısıl denge denklemi kullanılır.

~~~text
C_th dT/dt = P_diss − (T − T_cool) / R_th
~~~

### 1.4   Sayısal deney

MATLAB/Simulink R2018b’de 2,5 ms sabit adımlı ode4 çözücüsü kullanılmıştır. Sürekli zamanlı kontrolörün durum türevleri çözücünün ara adımlarında da hesaplanır. Kayıt frekansı 400 Hz’dir. Hız algılayıcısının birinci dereceden modeli için zaman sabiti 20 ms, yakıt valfinin nominal zaman sabiti ise 30 ms’dir. Benzetim adımı, gömülü bir kontrolörün örnekleme periyodunu belirlemez.

Benzetim betikleri zaman damgalarını, harita sınırlarını, akış denklemlerinin artıklarını, elektriksel durum göstergelerini ve yüke aktarılan gücü denetler. Akış denklemleri için kabul edilen en büyük artık 10⁻⁹’dur. Kısa deneylerde istenen ve sağlanan güç arasındaki fark için eşik 200 W’tır. Bu denetimler sayısal tutarlılığı sınar. Modelin fiziksel doğruluğunu, eyleyicinin dayanımını veya bir işletme standardına uygunluğu kanıtlamaz.

### 1.5   Modelin dayanağı

Modelleme altyapısı ve örnek sistem mimarisi NASA’ya aittir. TG200 geometrisi, haritaları, çalışma programları, kayıp modeli, kontrolörleri ve varsayımları bu benzetim çalışmasına özgüdür. Generatör ve doğrultucu için projede geliştirilen harita işlevleri kullanılmıştır. NASA’nın bu tasarımı doğruladığı yönünde bir iddia yoktur.

*İlgili dosyalar — tg400_core.m, tg400_generator.m, tg400_rectifier.m, tg400_cable.m ve native_nozzle dizinindeki kaynak kodu açıklamaları.*

## 2   Görev profilinden deney çevrimine

![2   Görev profilinden deney çevrimine](../figures/tr/mission.png)

*Şekil 1. Tam saniyelere karşılık gelen değerler TG200_comparison.csv dosyasından alınmıştır. Bir saniyeden kısa süren tepe değerlerini saptamak için dinamik MAT dosyasındaki 720.001 zaman damgası kullanılır.*

Sentetik görev profili, çalışma sıcaklığına ulaşmış ve %50 yükte çalışan bir generatörle başlar. Uçak 20.000 ft’e tırmanır, seyir irtifasını korur, alçalır, pas geçer ve yer koşullarına döner. Güç talebi 100–200 kW arasında değişir. Sıcaklık, deniz seviyesinde Uluslararası Standart Atmosfer (ISA) değerindeyken en yüksek irtifada bu değerin 20 °C üzerine çıkar. Çevrim mühendislik incelemesi için hazırlanmıştır ve sertifikasyon amacı taşımaz.

Referans model görev boyunca 76,64583 kWh elektrik enerjisi sağlamış ve 35,06509 kg yakıt tüketmiştir. Sürekli rejim hesabında yakıt tüketimi 35,06358 kg bulunmuştur. Dinamik benzetimde T4 en çok 1.211,92 K’ye ulaşmıştır. Toplam yakıt tüketimlerinin birbirine yakın olması, tek tek geçici rejimlerdeki farkları gizleyebilir. Görevin tamamı yalnızca başlangıç modeliyle benzetilmiştir.

## 2.1   Karşılaştırmada kullanılan tırmanış kesiti

Kontrolörlerin karşılaştırılması için sistem 218. saniyedeki çalışma noktasında yeniden dengeye getirilmiş, benzetim 258. saniyeye kadar sürdürülmüştür. Önceki görev bölümlerinde biriken izleme hataları başlangıç koşullarına aktarılmamıştır. Bu kesitte mil hızı referansı yaklaşık 42.183 dev/dak’tan 42.423 dev/dak’a çıkarken hem yük atma hem de yük alma geçişleri gerçekleşir.

|Görev süresi|DA yükü|İncelenen durum
|---|---|---
|218–220 s|200 kW|İlk izleme davranışı
|220–224 s|200 → 180 kW|5 kW/s hızla yük atma
|224–252 s|180 kW|Sabit yükte kalan hata
|252–255 s|180 → 200 kW|6,67 kW/s hızla yük alma
|255–258 s|200 kW|Toparlanma

Görev profili, tanımlı komut noktaları arasında doğrusal ara değerleme ile oluşturulmuştur. h irtifayı (ft), T₂ giriş sıcaklığını (°R), T_ref ise sıcak gün tasarım noktasındaki giriş sıcaklığını göstermek üzere mil hızı referansı aşağıdaki bağıntıyla hesaplanır.

~~~text
r = 45000 max[0,90; (0,90 + 0,10 h/20000) √(T₂/T_ref)]
~~~

### 2.2   Hata tanımları ve başarım ölçütleri

Kontrolörün geri beslemesinde algılanan hız n, başarım hesabında ise modelin gerçek mil hızı N kullanılır. Raporlanan hatanın pozitif olması, mil hızının referansı aştığını gösterir. Algılayıcı gürültüsü, gecikme ve türev etkisi incelenirken bu ayrım önemlidir.

~~~text
e = r − n                     ε = N − r
RMSE = √[Σ εᵢ² / M]          E_peak = max |εᵢ|
b = Σ εᵢ / M                  RMSE² = b² + Σ (εᵢ − b)² / M
~~~

Örnek sayısı M tırmanışta 16.001, hızlı ivmelenmede 6.001’dir. Başlangıç ve bitiş noktaları hesaba katılır. Her örnek eşit ağırlıktadır. Süreler, M − 1 zaman aralığının her birinde sol uçtaki durum esas alınarak hesaplanır. Yakıt tüketimi için kg/s cinsinden gerçek debinin integrali trapez yöntemiyle alınır.

Yükün sabit kaldığı 28 saniye, tırmanış kesitinin %70’ini oluşturur. MPC’de işaretli hatanın ortalaması +0,1247 dev/dak’tır. Bu değerin karesi, hata kareleri ortalamasının yaklaşık %92’sine karşılık gelir. Zaman sabiti 20 ms olan bir algılayıcı, saniyede 6 dev/dak artan bir hız işaretini yaklaşık 0,12 dev/dak geriden izler. Bu hesap ortalama hatanın büyüklüğüyle uyumludur, ancak hatanın tek nedeninin algılayıcı olduğunu göstermez.

## 3   Kalibrasyon ve yakıt debisi kısıtları

Her denge noktasında, istenen DA gücünü sağlayacak generatör momenti hesaplanır. Gaz yolu bileşenleri yeniden eşleştirilerek elde edilen yakıt debisi örneklerine en küçük kareler yöntemiyle ikinci dereceden bir yüzey uydurulur. P, o andaki yük kestirimidir (kW). Kestirimde yalnızca güncel yük komutu kullanılır. Tırmanışın başında, ortasında ve sonunda karşılaşılan atmosfer koşullarının her biri için 180, 190 ve 200 kW yüklerde hesap yapılmıştır.

~~~text
u = (P − 190)/10                 v = (r − 42303,183)/125
φ = [1, u, v, u², uv, v²]ᵀ       F = cᵀφ
c = arg min ||X c − Y||²         Xᵢ = φᵢᵀ
~~~

F, çalışma noktasına bağlı yakıt debisidir (lbm/s). Zorlama deneyinde u = (P − 175)/25 ve v = (r − 44.000)/1.000 alınır. Her hızda üç yük değeri kullanılır. Bu değerler 43.000 dev/dak’ta 150, 165 ve 180 kW, 44.000 dev/dak’ta 150, 170 ve 190 kW, 45.000 dev/dak’ta ise 150, 175 ve 200 kW’tır.

|Terim|Tırmanışta c|Sıcak gün ve yüksek irtifada c
|---|---|---
|Sabit|0,054495502|0,039842965
|u|0,001737661|0,004574641
|v|−0,000760312|−0,000427426
|u²|0,000025056|0,000251892
|uv|−0,000008254|−0,000546728
|v²|−0,000006017|0,000255124

### 3.1   Mil dinamiğinin yerel modeli

Mil yükü sabit tutularak yakıt debisi tırmanışta 0,001 lbm/s, zorlama deneyinde 0,0003 lbm/s artırılır. Ayrı bir hesapta mil hızı 25 dev/dak artırılır. Böylece mil ivmesinin yakıt debisine ve hıza göre kısmi türevleri g ve a kestirilir. Her türev için normalize edilmiş hızın doğrusal bir fonksiyonu belirlenir. z, algılanan hızın normalize edilip [−1, 1] aralığına sınırlandırılmış değeridir.

~~~text
dδN/dt ≈ a δN + g δf         δN = N − r       δf = f − F
Tırmanış    g = 232400,91 − 264,81 z       a = −0,04604 + 0,00417 z
Zorlama   g = 216219,21 + 16299,21 z     a = 0,04111 − 0,08618 z
~~~

Yerel modelde r sabit kabul edilir. g’nin birimi (dev/dak)/s bölü (lbm/s), a’nın birimi ise s⁻¹’dir. Zorlama deneyinin hız aralığında a işaret değiştirir. MPC hesabında a sıfıra yaklaşırken ilgili ifadenin limit değeri kullanılır.

## 3.2   Pompaj marjı ve yakıt debisinin seçimi

Kompresörün pompaj sınırı, aynı düzeltilmiş hız eğrisi üzerindeki en yüksek basınç oranıyla modellenmiştir. Tepe noktasındaki basınç oranı Π_p ve düzeltilmiş debi W_p için ayrı ayrı ara değerleme yapılır. Ardından çalışma noktasının basınç oranı Π ve 2 numaralı istasyondaki düzeltilmiş debi W_c kullanılır. P₂ mutlak basıncı (psia), T₂ sıcaklığı (°R), W₂ ise girişteki kütlesel debiyi (lbm/s) gösterir.

~~~text
W_c = 0,45359237 W₂ √(T₂/518,67) / (P₂/14,695951)
SM = 100 [Π_p W_c / (Π W_p) − 1]
~~~

Pozitif pompaj marjı (SM), çalışma noktasının bu tanıma göre sınırdan ne kadar uzakta olduğunu gösterir. Nominal ve alternatif eğriler, tasarım noktası dışındaki kayıplar için farklı varsayımlara dayanır. Alternatif eğri yalnızca sonuçları yeniden değerlendirmek için kullanılır. Düşük debideki tepe noktası, işletme haritasında verilen Rline aralığının dışında kalabilir. İki eğri de ölçülmüş pompaj başlangıcını göstermez. Bu model belirsizliği, sayısal ara değerleme hatasından ayrı değerlendirilmelidir.

### 3.3   Yakıt valfi ve koruma işlevleri

Tırmanışta sıcaklığın yakıt debisine göre artış eğimi dT/df ve marjın azalma eğimi −dSM/df iki ayrı üst sınır belirler. Kod her iki paydayı da kendi biriminde en az bir alır. Yᵢ, i numaralı denge noktasında bağımsız olarak hesaplanan yakıt debisidir. Yüzeyden elde edilen F ile karıştırılmamalıdır. Her sınır için dokuz çalışma noktasındaki en küçük değer seçilir. 1.350 K sıcaklık ve %15 marj eşiklerine göre sırasıyla 10 K ve 2 yüzde puanı pay bırakılır.

~~~text
U_T = minᵢ [Yᵢ + (1340 − T4ᵢ) / max(1, T′ᵢ)]
U_S = minᵢ [Yᵢ + (SMᵢ − 17) / max(1, −SM′ᵢ)]
f_cmd = clip(f_raw, f_min, min(f_max, U_T, U_S))
df/dt = clip[(f_cmd − f)/τ_v, −R_f, R_f]
~~~

Burada clip, ilk bağımsız değişkeni verilen alt ve üst sınırlar arasında tutar. Valfin debi aralığı 0,0149801–0,0898803 lbm/s, debi değişim hızı sınırı R_f = 0,066667 lbm/s²’dir. Tırmanışta integral yığılmasını önlemek için kullanılan geri hesaplama terimi A, valfin gerçek zaman sabiti τ_v ile hesaplanır. Bu değer yavaş valf deneyinde 60 ms’dir. Böylece geri hesaplamada gerçekleşen debi değişim hızı dikkate alınırken MPC öngörüsünde 30 ms korunur. Bölüm 10’da sabit sınırlar ve bu düzeltme zorlama deneyi için değiştirilmiştir [5, 6].

~~~text
A = 10 [f + τ_v df/dt − f_raw]
~~~

*İlgili dosyalar — calibrate200.m, six_speed.m, TG200/peaks.csv ve peak_sensitivity.csv. SM yüzde, iki marj arasındaki fark ise yüzde puanı cinsinden verilir.*

## 4   Hıza bağlı doğrusal model öngörülü kontrol

### 4.1   Öngörü modeli

Her hesap adımında tek karar değişkenli bir karesel programlama problemi çözülür. Öngörü ufku boyunca on zaman noktası kullanılır. Yerel model ile valf komutunun ufuk boyunca sabit kaldığı varsayılır. Durum değişkenleri hız hatası ve valf debisidir. İntegral terimi I, denge debisini F + I değerine kaydırır. Her bir öngörü anı h ve valf zaman sabiti τ = 0,03 s olmak üzere, sabit Δ artımına karşı hız yanıtı valfin üstel yanıtının integrali alınarak elde edilir.

~~~text
hⱼ = j H/10,  j = 1,…,10           L(h) = [exp(ah) − 1]/a
B(h) = [exp(ah) − exp(−h/τ)] / (a + 1/τ)
y₀(h) = −exp(ah) e + g B(h) [f − F − I]
S(h) = g [L(h) − B(h)]              y(h) = y₀(h) + S(h) Δ
~~~

a = 0 için L(h) = h’dir. İlk terim ölçülen hızın başlangıçtaki işaretli sapmasının zamanla değişimini verir. B, yakıt debisinin başlangıçtaki farkının sönümlenerek hız yanıtına yaptığı katkıyı belirler. Evrişim integralinin kalan bölümü sabit tutulan komut artımıyla çarpılır.

### 4.2   En uygun komut artımının hesabı

~~~text
J(Δ) = Σ [y₀(hⱼ) + S(hⱼ) Δ]² + ρ Δ²
Δ* = −Sᵀ y₀ / (Sᵀ S + ρ)            ρ = 1000000
f_raw = F + I + Δ*                  dI/dt = 0,00020 e + A
~~~

J’nin Δ’ya göre türevi birinci derecedendir ve ikinci türevi pozitiftir. Bu nedenle kısıtsız çözümü izin verilen aralığa sınırlandırmak, alt ve üst sınırları olan bu tek değişkenli problemi de çözer. Debi değişim hızı kısıtı daha sonra valf modelinde uygulanır. Eniyileme sırasında gelecekte hangi hız veya sıcaklık kısıtlarının etkinleşeceği hesaplanmaz. Son durum kısıt kümesi tanımlanmamış, problemin sonraki adımlarda da çözülebilir kalacağı kanıtlanmamıştır [7].

Öngörü ufku için 140, 80 ve 50 ms denenmiştir. Bu deneyde ufuk kısaldıkça kontrolör daha hızlı yanıt vermiştir. Yalnızca bu üç değer karşılaştırılmıştır. Öngörüde o andaki güç talebi kullanılır. Hızlı ivmelenmede sınırlandırma öncesi yakıt talebi sağlanabilir debinin çok üzerine çıkabilir.

*Uygulama — controllers200/six_speed.m içinde kip 1. Ayarlar six_run.m, değiştirilmiş doyma mantığı stress_speed.m dosyasındadır.*

## 5   İkinci dereceden yakıt haritasına dayalı kontrol

### 5.1   Uyarlamalı kontrol

Bu çalışmada ikinci dereceden yakıt yüzeyinin katsayıları çevrim içi olarak düzeltilir. Kalibrasyonla elde edilen F korunur. Altı elemanlı θ katsayı vektörünün başlangıç değeri sıfırdır. Normalizasyon, uyarlama hızını regresör vektörünün enerjisine göre ölçekler. Sızıntı terimi hata yokken düzeltmeleri sıfıra yaklaştırır. Bu uygulama için seçilen kazançların kararlılığı, gürbüz uyarlama kuramından [8] doğrudan çıkarılamaz.

~~~text
f_raw = F + θᵀφ + k e
dθ/dt = φ (γ e + A)/(φᵀφ) − 0,02 θ           γ = (6 s⁻¹) k
~~~

Sabit terim paydanın sıfır olmasını önler. Valf talebi izleyemediğinde A ile belirlenen düzeltme, o andaki regresör vektörü doğrultusunda katsayılara dağıtılır. k için 0,00005, 0,00009 ve 0,00014 (lbm/s)/(dev/dak) değerleri denenmiştir. Nominal koşulda en küçük hatayı veren ayar, valf zaman sabitinin iki katına çıkarılmasından en fazla etkilenen ayardır. Sonuçlar Bölüm 9’da incelenmiştir.

### 5.2   İkinci dereceden ileri besleme, PI ve bozucu giriş gözlemcisi

Zaman sabiti τ_d = 0,06 s olan iki birinci dereceden süzgeçle hızın türevi ve yakıt debisinin denge değerinden sapması kestirilir. Yerel mil denkleminden yararlanılarak bu işaretler, yakıt girişine indirgenmiş eşdeğer bir toplamsal bozucuya dönüştürülür [9]. Gözlemciye algılanan hız uygulandığı için algılayıcı gecikmesi ve gürültüsü kestirimi etkiler.

~~~text
dz_n/dt = (n − z_n) / τ_d           dz_f/dt = (f − F − z_f) / τ_d
d_hat = (dz_n/dt + a e) / g − z_f
f_raw = F + k e + I − d_hat          dI/dt = k_i e + A       k_i = (4 s⁻¹) k
~~~

Başlangıçta z_n denge noktasındaki mil hızına eşittir. z_f ve I sıfırdır. Uyarlamalı tasarımla aynı k değerleri denenmiştir. Nominal RMSE en küçük değerini ikinci ayarda almıştır. Geri besleme kazancının artması tepe hatasını azaltırken tüm kayıt boyunca başarımı iyileştirmeyebilir. Üçüncü ayarda ikinciye göre tepe hatası düşmüş, ancak RMSE 0,142’den 0,167 dev/dak’a yükselmiştir.

Yük kestirimindeki sistematik sapma, bu tasarımın davranışını anlamak açısından önemlidir. Gözlemci, denge debisi hesabındaki sistematik hatanın bir bölümünü giderebilir. Gerçek bozucu doğrudan ölçülmediğinden kestirim, model ve algılayıcı hatalarının etkilerini de içerir.

## 6   Üç alternatif kontrolör tasarımı

### 6.1   Kazançları hıza göre ayarlanan sabit yapılı H∞ kontrolörü

Tasarımda üç ayrı hız için a ve g sabit alınır. Doğrusal modele valf ve algılayıcı kutupları da katılır. Ayarlanabilir kontrolör yapısında süzgeçli türev terimi bulunur. Uygulamada yalnızca ölçülen hızın türevi alınır. Böylece referanstaki ani değişim türev terimine doğrudan yansımaz.

~~~text
G(s) = g / [(s − a)(1 + 0,03s)(1 + 0,02s)]
K(s) = k_p + k_i/s + k_d s/(1 + 0,01s)
S = 1/(1 + KG)                       T = KG/(1 + KG)
Z = [(0,35 + w/s) S, 2200 K S, (0,3 + s/65) T]ᵀ
γ_grid = max { ||Z(iω)||₂  |  ω ∈ Ω }
~~~

Ω, örneklenen açısal frekansların kümesidir. w = 8, 18 ve 32 rad/s için yerel simpleks aramasıyla bu tepe değeri en küçüklenir. Arama, kazançların logaritmaları üzerinde kısıtsız olarak yürütülür. Üstel dönüşümle pozitif kazançlar elde edilir. Sabit çalışma noktasında kapalı çevrim karakteristik denkleminin kararsız kökler verdiği çözümler elenir. Aramada 10⁻³–10⁴ rad/s aralığında 450 frekans, doğrulamada 10⁻⁵–10⁶ rad/s aralığında 30.000 frekans kullanılmıştır. Sabit bir kontrolör ailesi için sonlu sayıda frekansta yaklaşık çözüm aranmıştır. Yapılandırılmış sentez için [10] temel alınabilecek bir kaynaktır. Burada o çalışmadaki düzgün olmayan eniyileme algoritması uygulanmamış, tüm frekanslar için bir üst sınır kanıtlanmamıştır.

### 6.2   Kontrolörün gerçeklenmesi

~~~text
dz/dt = (n − z)/0,01                f_raw = F + k_p e + I − k_d dz/dt
dI/dt = k_i e + A
~~~

Tırmanışta en küçük RMSE’yi w = 32 ayarı vermiştir. Kazanç sıralama yönteminde kontrolör kazançları aşağıdaki noktalar arasında doğrusal ara değerlemeyle belirlenir. Aralık dışında en yakın uç değeri alınır. Çizelgedeki kazançlar 10⁻⁶ ile çarpılmalıdır. Hız birimi dev/dak olmak üzere k_p, k_i ve k_d birimleri sırasıyla (lbm/s)/(dev/dak), (lbm/s²)/(dev/dak) ve lbm/(dev/dak)’tır. Hıza göre değişen kapalı çevrim için küresel kararlılık kanıtı sunulmamıştır.

|Hız (dev/dak)|k_p × 10⁶|k_i × 10⁶|k_d × 10⁶|Tepe değer
|---|---|---|---|---
|42178,18|96,356|105,812|3,862|1,522
|42303,18|93,948|5,073|3,803|1,498
|42428,18|94,033|4,413|3,806|1,498

*Kaynak — hinf_gains.csv. Zorlama deneyi için sentez 43.000, 44.000 ve 45.000 dev/dak’ta tekrarlanmıştır. İntegral kazancı küçük olduğunda doymadan çıkıştaki toparlanma geri hesaplama terimine duyarlıdır.*

## 6.3   Doğrusal olmayan dinamik tersleme ve ESO

Genişletilmiş durum gözlemcisi (ESO), mil ivmesi üzerindeki toplam bozucu etkiyi iki durum değişkeniyle kestirir. Kontrolör istenen ivmeyi normalize edilmiş eşdeğer bir yük artımına dönüştürür ve doğrusal olmayan yakıt yüzeyinden gerekli debiyi hesaplar. Bu yerel tersleme sayesinde her kontrol adımında gaz yolu için Newton yöntemini çalıştırmak gerekmez. Sonucun doğruluğu yüzeyin verilere ne ölçüde uyduğuna bağlıdır.

g_q = φᵀc_g bağıntısındaki c_g, G matrisinin ikinci sütununda yer alan dokuz yakıt kazancına en küçük kareler yöntemiyle uydurulan katsayı vektörüdür. Bu kazanç, MPC’de kullanılan ve yalnızca hıza bağlı olan kazançtan farklıdır. Yenilik işareti ν, ölçülen hız ile kestirilen hız x arasındaki farktır. d durumu toplam ivme bozucusunu (dev/dak)/s cinsinden kestirir. Gözlemci parametreleri [11]’deki bant genişliği yaklaşımına göre belirlenmiştir.

~~~text
ν = n − x           dx/dt = −a e + g_q (f − F) + d + 2 w ν
dd/dt = w² ν         s_F = c₂ + 2 c₄ u + c₅ v
Δu = clip{[(b + a)e − d] / (g_q s_F), −5, 5}
f_raw = F + s_F Δu + c₄ Δu² + I
dI/dt = 2 b e / g_q + A
~~~

Katsayı indisleri birden başlar. Δu, 10 kW biriminde yük düzeltmesidir. Son karesel terim, v sabitken F’nin u + Δu noktasında hesaplanmasından gelir. ±50 kW’lık düzeltme sınırı, yüzeyin uydurulduğu 180–200 kW aralığının dışına çıkılmasına izin verir. Bu durumda yüzey ve kazanç için dış değerleme yapılması bir belirsizlik kaynağıdır. Kod g_q ve s_F değerlerinin sıfırdan farklı kaldığını varsayar.

|Deneme|Geri besleme b (rad/s)|Gözlemci w (rad/s)|Tırmanış RMSE (dev/dak)
|---|---|---|---
|1|10|12|0,18422
|2|18|18|0,14791
|3|26|24|0,14025

Yük kestiriminde sistematik sapma olduğunda u, F’yi, yerel eğimi ve g_q’yu birlikte etkiler. Bu deneyde bozucunun yalnızca ileri besleme terimine uygulandığını varsaymak hatalı olur.

*Uygulama — configure_six.m ve new_laws.m, kip 5. Hesap sürekli rejim haritasına ve yerel türevlere dayanır. Türbin gücü çevrim içi olarak ayrıca ölçülmez.*

## 6.4   PI kontrolörü ve referans düzenleyici

Referans düzenleyici, PI kontrolörüne giren hatayı ölçekler. İleri beslemede referansın tamamı kullanılır. Her adımda ölçülen hızın sabit kaldığı varsayılır. İntegral etkisi ve birinci dereceden valf dinamiği hesaba katılarak ilerideki tek bir an için yakıt debisi öngörülür. Bu sınırlı yaklaşım, gelecekteki bütün durumları izin verilen değişmez bir küme içinde sınayan düzenleyicilerden [12] farklıdır.

~~~text
k_p = b/g       k_i = 4 k_p       h = 0,12 s       D = exp(−h/τ)
f_free = D f + (1 − D)(F + I)
m = [(1 − D) k_p + (h − τ(1 − D)) k_i] e
f_pred = f_free + α m
~~~

Yerel üst sınır U, fiziksel üst sınırın, ortak debi sınırlarının, sıcaklık ve pompaj marjı kestirimlerinden elde edilen sınırların ve F + (a e + 1000)/g değerinin en küçüğüdür. Yerel alt sınır L ise fiziksel alt sınır ile F + (a e − 1000)/g değerinin büyüğüdür. T4 ve marj için en küçük kareler kestirimleri, eğimler için kalibrasyon örneklerindeki en büyük eğim büyüklükleri kullanılır.

~~~text
U_T,local = F + (1340 − T4_fit) / maxᵢ T′ᵢ
U_S,local = F + (SM_fit − 17) / maxᵢ (−SM′ᵢ)
~~~

m pozitifse α = clip[(U − f_free)/m, 0, 1] alınır. m negatifse U yerine L kullanılır. m sıfırsa α = 1’dir. Serbest yanıt öngörüsü sınırların dışındaysa bu tek yönlü kural, çözümün yeniden izin verilen bölgeye dönmesini garanti etmez. Kod ayrıca en küçük ve en büyük değer seçimiyle komutu sınırlar [5].

~~~text
e_g = α e                 q = F + k_p e_g + I
f_raw = min[U, max(L,q)]
dI/dt = k_i e_g + 10(f_raw − q) + A
~~~

Bant genişliği için 12, 22 ve 32 rad/s denenmiştir. Başlangıçta öngörülen ±300 (dev/dak)/s ivme sınırı altında, alt ısıl değer nominalin %95’ine düştüğünde çalışma noktası harita dışına çıkmıştır. Yerel kazanca göre 0,055 lbm/s dolayında %5’lik bir yakıt düzeltmesi yaklaşık 640 (dev/dak)/s’ye karşılık gelir. Kontrolörün yeterli düzeltmeyi yapamaması olası bir nedendir. Kayıtlar tek başına nedensellik kurmaya yetmez. Sınır ±1.000 (dev/dak)/s’ye genişletilerek ayar ve parametre deneyleri tekrarlanmıştır. Bu tasarım değişikliği deney sonuçlarından yararlanılarak yapılmıştır.

*İlgili kayıtlar — more6.log, ilk tasarımın six_6_* dosyaları ve güncellenmiş governed_* dosyaları. Karşılaştırmaya yalnızca güncellenmiş sonuçlar alınmıştır.*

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

## 7.1   Yük atma ve yük alma

![7.1   Yük atma ve yük alma](../figures/tr/climb0.png)

*Şekil 2. 400 Hz’de örneklenmiş birer saniyelik dört zaman aralığı. Üstteki grafikler yükün azaltılmaya başlandığı ve azaltmanın tamamlandığı anları, alttakiler anma gücüne dönüşü gösterir. Düşey eksen ölçekleri farklıdır.*

MPC’nin en büyük mutlak hatası t ≈ 220,14 s anında ortaya çıkar. Uyarlamalı kontrolör ve PI + DOB ise 200 kW’a dönüldükten sonra sırasıyla t = 255,13 s ve t = 255,14 s anlarında en büyük hatalarına ulaşır. Yalnızca çevrimdeki en büyük hataya bakılırsa hangi yük geçişinin hangi çevrimi uyardığı görülmez. PI + DOB’nin yük alma sonrasında ters yöndeki sapması daha büyük olduğundan tepe hatası da artmıştır.

## 7.2   Diğer geri besleme yasaları

![7.2   Diğer geri besleme yasaları](../figures/tr/climb3.png)

*Şekil 3. Diğer üç kontrolörün Şekil 2 ile aynı zaman aralıklarındaki yanıtları. Her grafiğin düşey ölçeği ayrıdır. Hata, gerçek mil hızından referans çıkarılarak hesaplanmıştır.*

H∞ kontrolöründe tepe hatası t = 220,855 s anında, MPC’ye göre daha geç oluşur. Dinamik terslemeli kontrolör ve referans düzenleyicili PI için en büyük hatalar t ≈ 255,14 s anında oluşur. H∞ yanıtında ters yöndeki sapma daha küçük, referanstan uzak kalma süresi ise daha uzundur. Referans düzenleyicinin hesapladığı ölçek katsayısı kaydedilmediğinden nominal deneyde iç sınırlayıcının devreye girip girmediği belirlenemez.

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

![8.2   Başarım sıralamasını değiştiren koşullar](../figures/tr/six_comparison.png)

*Şekil 4. Renkler her sütunda ayrı ayrı belirlenmiştir. Koyu yeşil, ilgili koşulda en düşük hatayı gösterir. AİD, yakıtın alt ısıl değeridir (LHV).*

PI + DOB, kayıt süresinin tamamında hem ortalama hem de en kötü durum RMSE’si bakımından en iyi sonucu vermiştir. H∞, sekiz deneydeki en büyük mutlak hatayı ve gürültü deneyindeki tepe hatasını en düşük düzeyde tutmuştur. Eylemsizlik momenti değiştiğinde ve ölçüme gürültü eklendiğinde en düşük RMSE’yi MPC sağlamıştır. Kontrolör seçimi, sapmanın ne kadar sürdüğüne ve tek bir büyük sapmaya ne ölçüde önem verildiğine bağlıdır.

Altı kontrolörün beşinde en büyük mutlak hata, alt ısıl değerin düşürüldüğü deneyin başlangıcından 0,078–0,118 s sonra oluşmuştur. Bu deneyde ilk iki saniye değerlendirme dışı bırakıldığında MPC’nin RMSE’si 2,458’den 0,167 dev/dak’a, PI + DOB’ninki ise 2,252’den 0,145 dev/dak’a düşmüştür. Sekiz deneyin 220–258 s aralığı için en kötü durum RMSE’sini en aza indiren kontrolör MPC’dir. Dolayısıyla başlangıç geçişi ile yük değişimlerini ayrı değerlendirmek gerekir.

Toplam 54 benzetimin tamamı nominal %15 marj ve 1.350 K sıcaklık ölçütlerini sağlamıştır. En düşük nominal marj %21,40, en yüksek T4 ise 1.101,83 K’dir. Alternatif eğriye göre 53 benzetimde marj kayıt boyunca, kalan benzetimde ise 16.001 örneğin 14.764’ünde %15’in altındadır. Tırmanışta gerçek yakıt debisinin ortak üst sınıra ulaştığı bir örnek kaydedilmemiştir.

## 9   Valf dinamiğine duyarlılık

![9   Valf dinamiğine duyarlılık](../figures/tr/lag.png)

*Şekil 5. Valf zaman sabiti 60 ms’ye çıkarıldığında üçüncü ayarda sürekli salınım oluşmuştur. Alttaki grafikte küçük kazançların etkisini ayırt edebilmek için üçüncü ayar gösterilmemiştir. Daha düşük kazançlarla yapılan ek deneyler, ana karşılaştırmada seçilen ayarın yerine geçmez.*

Yükün 180 kW’ta sabit kaldığı 230–250 s aralığında üçüncü ayarın RMSE’si 45,07 dev/dak’tır. Hatanın ortalama değerini kestiği anlardan salınım frekansı yaklaşık 2,8 Hz olarak kestirilmiştir. Son beş saniyede RMSE hâlâ 43,0 dev/dak’tır. Salınım kayıt boyunca sürmüştür. Bu bulgu, hatanın sınırsız büyüdüğünü kanıtlamaz.

İkinci ayarda yavaş valfle tüm çevrim için RMSE 0,196 dev/dak’a düşerken nominal RMSE 0,13228’den 0,13479 dev/dak’a yükselmiştir. Bu ayarda hem oransal kazanç hem de uyarlama hızı azaldığından etkileri birbirinden ayrılamaz. Seçilen ayar değiştirilmeden önce ikinci ayar tüm parametre değişimlerinde sınanmalıdır.

*Kaynaklar — lag_check.csv ve lag_traces.csv. Başlangıç ve bitişteki sabit yük aralıkları süre ve çalışma noktası bakımından farklıdır.*

## 10   Sınırlayıcıları devreye sokan deney çevrimi

Tırmanışta ortak yakıt debisi sınırına ulaşılmamıştır. Bu nedenle ikinci çevrimde, koruma işlevleri devredeyken milin sağlayabileceğinden daha büyük bir ivme istenmiştir. 15 saniyelik bu deneyde basınç irtifası 20.000 ft, sıcaklık ise standart atmosfer değerinin 20 °C üzerinde sabit tutulur. Tasarım noktasında giriş basıncı 6,759 psia, sıcaklığı 483,41 °R’dir. Sistem başlangıçta 43.000 dev/dak hızda ve 150 kW yükte senkron çalışmaktadır.

|Deney süresi|Mil hızı referansı (dev/dak)|Elektriksel yük
|---|---|---
|0–1 s|43.000|150 kW
|1–1,5 s|43.000 → 45.000|150 → 170 kW
|1,5–5 s|45.000|170 kW
|5–5,3 s|45.000|170 → 200 kW
|5,3–7 s|45.000|200 kW
|7–7,3 s|45.000|200 → 150 kW
|7,3–9 s|45.000|150 kW
|9–12 s|45.000 → 43.000|150 kW
|12–15 s|43.000|150 kW

### 10.1   Yakıt debisi sınırlarının belirlenmesi

42.660–45.540 dev/dak aralığında 90 dev/dak’lık adımlarla önce %15,05 nominal marja karşılık gelen Rline değeri ara değerlemeyle bulunur. Rline sabit tutularak türbin ve lüle denklemlerinden yakıt debisi ile genişleme oranı hesaplanır. İkinci çözümde hedef sıcaklık 1.349 K’dir. Harita bu sıcaklığa erişilmeden sonlanırsa sıcaklık kısıtının etkin olmaması için ilgili hücreye valfin fiziksel üst sınırı yazılır.

Çizelgedeki iki yakıt debisi sınırı yaklaşık 43.789 dev/dak’ta kesişir. 43.740 dev/dak’ta pompaj ve sıcaklık sınırlarına karşılık gelen debiler sırasıyla 0,047707 ve 0,047915 lbm/s’dir. 43.830 dev/dak’ta bu değerler 0,048318 ve 0,048143 lbm/s olur. Hız referansı, değerlendirme eşiklerini değiştirmeden her iki bölgeden geçer.

Kontrolör, algılanan hıza göre iki sınırı ara değerlemeyle belirler ve yakıt talebini sınırlar. Fiziksel valf bu komutu kendi zaman sabiti ve debi değişim hızı kısıtı altında izler. Koruma, kullanılan haritanın doğruluğuna bağlıdır. T4 ve SM benzetimden sonra sistem çıktılarından ayrı ayrı hesaplanır.

## 10.2   Doyma ve toparlanma

Geri hesaplama kullanılan ilk benzetimde H∞ kontrolörüyle mil hızı en çok 44.164 dev/dak’a ulaşmış, deney sonunda işaretli hata −383 dev/dak olmuştur. En düşük hız 42.428 dev/dak’a inerek koruma çizelgesinin altına düşmüştür. Bu durumda ara değerleme işlevi en yakın uç değeri kullanır. Kaydın bir bölümünde tasarım aralığı dışına çıkıldığından bu ön deney yalnızca sorunun incelenmesi amacıyla kullanılmıştır.

|Ön deney|RMSE (dev/dak)|Tepe (dev/dak)|Son hata (dev/dak)
|---|---|---|---
|MPC|266,40|1433,49|−0,169
|PI + DOB|253,06|1438,09|+0,002
|H∞|820,48|1436,95|−382,891

Son karşılaştırmada üç kontrolöre de koşullu integrasyon [6] uygulanmıştır. I_dot_free, geri besleme yasasından A düzeltmesi çıkarıldığında elde edilen integral teriminin değişim hızıdır. Aşağıdaki ℓ büyüklüğü, istenen komut ile valfin o anda gerçekleştirebildiği komut arasındaki farkı gösterir.

~~~text
ℓ = f_raw − f − τ_v df/dt
|ℓ| > 10⁻¹⁰ ve ℓ I_dot_free > 0 ise dI/dt = 0
Diğer durumlarda dI/dt = I_dot_free
~~~

Bu kural, doyma etkisini artıracak integral güncellemesini durdurur. Valfin istenen çalışma aralığına dönmesine yardımcı olan güncellemelere izin verir. Değişiklik ön deney sonuçları görüldükten sonra yapılmıştır. Zorlama deneyi, düzeltilmiş kontrolörlerin bilinen bir çevrimdeki başarımını gösterir. Bu sonuçlarla integral yığılmasını önleme yöntemlerinden birinin genel olarak üstün olduğu söylenemez.

### 10.3   Sınırlama süreleri ve ihlaller

~~~text
Pompaj sınırlayıcısı etkin   ⇔   f_raw > U_S + 10⁻⁹ ve U_S < U_T
Sıcaklık sınırlayıcısı etkin  ⇔   f_raw > U_T + 10⁻⁹ ve U_T < U_S
Sınır ihlali   ⇔   SM < %15 veya T4 > 1350 K
~~~

İlk iki koşul, yakıt seçiciye giren lbm/s cinsinden komutlarla ilgilidir. Valf, zamanla değişen bir sınırı gecikmeyle izleyebilir. Sınır ihlali ancak sistemin hesaplanan marjı veya sıcaklığı ilgili eşiği geçtiğinde oluşur. Marjdaki eksilme yüzde puanı, sıcaklık aşımı kelvin cinsinden verilir.

*Kaynaklar — stress_pilot/, pilot.csv, stress_speed.m ve stress_report.m. Ön deneydeki en düşük hız, çizelgenin 42.660 dev/dak’lık alt sınırının altına düşmüştür. İlgili doğrulama hatası stress_pilot/stress2.log dosyasında kayıtlıdır.*

## 11   Koruma işlevleri devredeyken geçici rejim

![11   Koruma işlevleri devredeyken geçici rejim](../figures/tr/stress_comparison.png)

*Şekil 6. Renkli şeritler, kontrolörün etkin üst sınırdan daha fazla yakıt istediği zaman aralıklarını gösterir. Kırmızı çizgiler %15 marj ve 1.350 K sıcaklık eşikleridir. Üç kontrolörün yanıtları ilk hız rampasında büyük ölçüde çakışır.*

MPC’de pompaj sınırlayıcısı t = 1,0075 s anında, sıcaklık sınırlayıcısı t = 1,675 s anında devreye girer. Sıcaklık sınırlayıcısı 2,585–2,7425 s aralığında yeniden etkindir. PI + DOB ve H∞ kontrolörlerinde sınırlayıcılar t = 1,6775 s anında görev değiştirir ve sıcaklık sınırlayıcısı yalnızca bir kez devreye girer. Bu süreler, kaydedilen sınırlandırma öncesi yakıt talebi ve iki debi sınırından belirlenmiştir.

## 11.1   Yakıt komutu ve gerçekleşen debi

![11.1   Yakıt komutu ve gerçekleşen debi](../figures/tr/selector.png)

*Şekil 7. MPC’nin yakıt talebi sınırı aştığında seçici çıkışı iki üst sınırdan küçük olanını izler. Valf, seçilen komuta gecikmeli ve sınırlı bir değişim hızıyla yanıt verir. İkinci müdahale 1 Hz’lik bir kayıtta gözden kaçabilecek kadar kısadır.*

Her üç kontrolörde de en büyük hız açığı, yükselen hız rampasının sona erdiği t = 1,5 s anında oluşur. O anda pompaj sınırlayıcısı hâlâ devrededir. Sıcaklık sınırlayıcısı daha sonra, toparlanma evresinde etkilidir. Başlangıçtaki en büyük hatayı iki sınırlayıcının aynı anda devreye girmesine bağlamak, kaydedilen olay sırasıyla çelişir.

## 11.2   Pompaj marjındaki belirsizlik

![11.2   Pompaj marjındaki belirsizlik](../figures/tr/headroom.png)

*Şekil 8. Alternatif marj, aynı çalışma noktaları ve farklı bir tepe eğrisi kullanılarak hesaplanmıştır. Kırmızı yatay çizgiler eşikleri gösterir. Üç kontrolörün sıcaklık ve nominal marj eğrileri büyük ölçüde çakışır.*

Nominal eğriye göre sınıra kalan en küçük pay, marjda yaklaşık 0,493 yüzde puanı, sıcaklıkta ise 6,18 K’dir. Alternatif eğriye göre en düşük marj yaklaşık %2,86’dır. Eğri seçiminin etkisi, kontrolörler arasındaki farklardan çok daha büyüktür. Bu nedenle hız hatasını 1 dev/dak’tan daha az düşürmeye çalışmadan önce kompresörün pompaj sınırı ölçülmeli ve belirsizlik payı belirlenmelidir.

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

## Ek A   Veri kaynakları ve deneylerin yinelenmesi

### A.1   Arşivin yapısı

TG200/ dizininde Simulink modeli, başlangıç tasarımı, bileşen haritaları ve kalibrasyon girdileri bulunur. Bazı ortak işlevlerde 400 eki korunmuş olsa da bu çalışmada TG200’e ait adlar ve güç değerleri geçerlidir. mission30/ dizini tüm görev profilini ve başlangıç modelinin sonuçlarını içerir. controllers200/ dizininde kontrolör tasarımları, deney kayıtları, karşılaştırma özetleri ve sınırlayıcıların devreye girip çıktığı zamanlar yer alır. Aşağıdaki dosya adları bu son dizine göredir.

|Veri|Dosya adı veya adlandırma biçimi
|---|---
|İlk üç kontrolörün ayarları|runMODE_TRIAL.mat
|Ek tasarımlar ve parametre deneyleri|six_MODE_TRIAL_CASE.mat
|Güncellenmiş 6. kip|governed_TRIAL_CASE.mat
|Ayar seçimi|six_tuning.csv
|Altı seçili ayar ve 48 ek benzetim|six_cases.csv
|Ek valf deneyleri|lag_check.csv, lag_traces.csv
|Ön deney ve son zorlama deneyleri|stress_pilot/, stress1.mat, stress3.mat, stress4.mat
|Debi sınırları ve olay zamanları|stress_bounds.csv, stress_events.csv

CASE = 0 nominal ayar deneyini belirtir. MODE = 1–6 değerleri Çizelge 1’deki sırayı izler. Uyarlamalı kontrolörle yapılan iki ek valf deneyi, 54 satırlık karşılaştırmaya dâhil değildir. Bu iki ek deneyden önce 18 ayar denemesi ve 48 parametre değişimiyle toplam 66 ayrı geçerli tırmanış kaydı elde edilmiştir. Eski six_6_* dosyaları ilk referans düzenleyiciye aittir ve sonuçlara katılmamıştır.

### A.2   Doğrulama

MATLAB’da tools/ dizininden audit_data çalıştırılarak çizelgeler kaydedilmiş zaman serileriyle karşılaştırılabilir, ön deney ile valf deneylerinin tanı verileri yeniden oluşturulabilir. Şekiller depo kök dizininden Python ile üretilir. Yineleme kılavuzu, haricî T-MATS bağımlılıklarını, MEX derleme adımlarını ve kayıt denetimiyle benzetimin tekrarı arasındaki farkı açıklar. build_stress çalıştırılmadan önce setup.mat dosyası calibrate200 ile oluşturulmalıdır. Toplu deney betiği mevcut dosya adlarını atladığı için yeni benzetimlerde temiz bir kopya kullanılmalıdır.

Veri paketinde 400 Hz’lik görev kaydı, 1 Hz’lik komut ve karşılaştırma dizileri ile 400 Hz’lik kontrolör kayıtları bulunur. Başarım ölçütleri tam çözünürlüklü kayıtlardan hesaplanmıştır. Şekillerde kullanılan zaman aralıkları ve çözünürlükler açıklamalarda belirtilmiştir. Kaynakça kuramsal dayanakları gösterir. Sayısal katsayılar, gerçekleme tercihleri ve başarım değerleri bu projede elde edilmiştir.

## Kaynaklar   /   Sistem modeli ve koruma

[1] J. W. Chapman, T. M. Lavelle, R. D. May, J. S. Litt ve T.-H. Guo. Toolbox for the Modeling and Analysis of Thermodynamic Systems (T-MATS) User’s Guide. NASA/TM-2014-216638, 2014. Bileşenlerin kurulumu ve çalışma esasları.

<https://ntrs.nasa.gov/citations/20140012486>

[2] J. W. Chapman, T. M. Lavelle, R. D. May, J. S. Litt ve T.-H. Guo. Propulsion System Simulation Using the Toolbox for the Modeling and Analysis of Thermodynamic Systems (T-MATS). NASA/TM-2014-218410, 2014. Bileşen denklikleri ve çözücü yapısı.

<https://ntrs.nasa.gov/citations/20150002325>

[3] NASA Glenn Research Center. T-MATS kaynak kodu ve sürüm geçmişi. Arşivdeki proje 1.3.3 sürümüyle çalışacak biçimde hazırlanmıştır. Lisans için TG200/LICENSE-TMATS.txt dosyasına, yerel değişiklikler için TG200/native_nozzle/ dizinine bakınız.

<https://github.com/nasa/T-MATS/releases>

[4] NASA. Electrical Modeling and Thermal Analysis Toolbox (EMTAT), LEW-20097-1. Elektriksel bileşenlerin ve ısıl süreçlerin modellenmesi. Çalışmada projeye özgü elektrik denklemleri ve veriler kullanılmıştır.

<https://software.nasa.gov/software/LEW-20097-1>

[5] R. D. May ve S. Garg. Reducing Conservatism in Aircraft Engine Response Using Conditionally Active Min-Max Limit Regulators. NASA/TM-2012-217814, GT2012-70017, 2012. Motor sınırlayıcılarının seçimi.

<https://ntrs.nasa.gov/citations/20130001593>

[6] K. J. Åström ve L. Rundqwist. Integrator Windup and How to Avoid It. American Control Conference, 1989, s. 1693–1698. Geri hesaplama ve koşullu integrasyon.

<https://doi.org/10.23919/ACC.1989.4790464>

## Kaynaklar   /   Geri besleme yöntemleri

[7] D. Q. Mayne, J. B. Rawlings, C. V. Rao ve P. O. M. Scokaert. Constrained model predictive control. Stability and optimality. Automatica 36(6), 2000, s. 789–814. Kayan ufuklu eniyileme ve dayandığı varsayımlar.

<https://doi.org/10.1016/S0005-1098(99)00214-9>

[8] K. S. Narendra ve A. M. Annaswamy. A new adaptive law for robust adaptation without persistent excitation. IEEE Transactions on Automatic Control 32(2), 1987, s. 134–145. Gürbüz uyarlama. Çalışmadaki normalize edilmiş güncelleme yasası projeye özgüdür.

<https://doi.org/10.1109/TAC.1987.1104543>

[9] W.-H. Chen, J. Yang, L. Guo ve S. Li. Disturbance-Observer-Based Control and Related Methods — An Overview. IEEE Transactions on Industrial Electronics 63(2), 2016, s. 1083–1095. Bozucu kestirimi ve etkisinin giderilmesi.

<https://doi.org/10.1109/TIE.2015.2478397>

[10] P. Apkarian ve D. Noll. Nonsmooth H∞ Synthesis. IEEE Transactions on Automatic Control 51(1), 2006, s. 71–86. Sabit yapılı kontrolör sentezi.

<https://doi.org/10.1109/TAC.2005.860290>

[11] Z. Gao. Scaling and Bandwidth-Parameterization Based Controller Tuning. American Control Conference, c. 6, 2003, s. 4989–4996. Gözlemci tabanlı kontrolde bant genişliğine göre parametre seçimi.

<https://doi.org/10.1109/ACC.2003.1242516>

[12] E. Garone, S. Di Cairano ve I. Kolmanovsky. Reference and command governors for systems with constraints. A survey on theory and applications. Automatica 75, 2017, s. 306–328. İzin verilen çalışma bölgesi ve referansın düzenlenmesi.

<https://doi.org/10.1016/j.automatica.2016.08.013>