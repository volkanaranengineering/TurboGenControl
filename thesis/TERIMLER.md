# Türkçe baskıda terim seçimi

[Tezin Türkçe metni](TEZ.md) ile [İngilizce kaynak metin](THESIS.md) aynı denklemleri, deney kayıtlarını ve kaynak numaralarını kullanır. Türkçe baskıda İTÜ tezleri ile Türkçe kontrol ve mühendislik yayınlarındaki kullanımlar esas alınmıştır. Bunlar terim seçimi için başvurulan örneklerdir. Çalışmanın İTÜ tarafından onaylandığı veya İTÜ tez şablonuna göre düzenlendiği anlamına gelmez.

| Kaynak metindeki terim | Türkçe karşılık | Bu çalışmadaki anlamı |
|---|---|---|
| Model predictive control | Model öngörülü kontrol (MPC) | On öngörü noktası ve ufuk boyunca sabit tek komut artımı |
| Gain scheduling | Kazanç sıralama | H∞ kazançlarının algılanan mil hızına göre çalışma noktaları arasında belirlenmesi |
| Scheduled linear MPC | Hıza bağlı doğrusal MPC | Yerel model katsayılarının algılanan hızla güncellenmesi |
| Robustness | Gürbüzlük | İncelenen koşullarda parametre ve giriş değişimlerine karşı başarım |
| Disturbance observer | Bozucu giriş gözlemcisi (DOB) | Yakıt girişine indirgenen eşdeğer bozucunun kestirimi |
| Extended state observer | Genişletilmiş durum gözlemcisi (ESO) | Mil hızının ve toplam ivme bozucusunun birlikte kestirimi |
| Nonlinear dynamic inversion | Doğrusal olmayan dinamik tersleme (NDI) | İvme isteğinden yerel yakıt haritası aracılığıyla debi hesabı |
| Reference governor | Referans düzenleyici | PI hatasını ölçekleyen, ileri besleme referansını değiştirmeyen düzenek |
| Anti-windup | İntegral yığılmasının önlenmesi | Tırmanışta geri hesaplama, son zorlama deneyinde koşullu integrasyon |
| Surge margin | Pompaj marjı (SM) | Kompresörün eş düzeltilmiş hızdaki tepe eğrisine göre hesaplanan marj |
| Load rejection / pickup | Yük atma / yük alma | Generatörün beslediği elektriksel yükün azalması / artması |
| Root mean square error | Kök ortalama kare hata (RMSE) | Hata karelerinin aritmetik ortalamasının karekökü |

## Öğretici makalede kullanılan ayrımlar

[Öğretici makalede](OGRETICI.md) kontrol, uygulanan yöntemi, denetleyici ise yakıt komutunu hesaplayan birimi ifade eder. Tezdeki “kontrolör” aynı birimi gösterir. Ölçümden elde edilen mevcut büyüklükler için kestirim, ileri bir zamana ilişkin model hesabı için öngörü sözcüğünü kullandık. Hız açığı, mil hızının referansın altında kaldığı durumdaki farkın büyüklüğüdür.

## Başvurulan Türkçe yayınlar

- M. E. Çimen ve diğerleri, [APJES, 9(2), 314–323 (2021)](https://dergipark.org.tr/tr/download/article-file/1329659#page=5), öngörü ufku ve kontrol ufku ayrımını açıklar.

- Sinan Muter’in [Model Öngörülü Kontrolün Farklı Nonlineer Proses Modelleri ile Sınanması](https://polen.itu.edu.tr/entities/publication/a48f8bea-32d5-4431-8e11-d40da057ff3f) başlıklı İTÜ tezi (2010), model öngörülü kontrol ve kazanç sıralama terimlerini birlikte kullanır.
- [Gazi Üniversitesi Mühendislik Mimarlık Fakültesi Dergisi’ndeki manyetik yastıklama çalışması](https://dergipark.org.tr/tr/download/article-file/225411#page=3) bozucu giriş gözlemcisi, kestirim, ileri besleme ve gürbüzlük terimlerine örnektir.
- [BŞEÜ Fen Bilimleri Dergisi, 13(1), 384–400 (2026)](https://dergipark.org.tr/tr/download/article-file/5474216#page=10) genişletilmiş durum gözlemcisi terimini kullanır.

Kısaltmalar MATLAB dosyalarıyla eşleştirme amacıyla korunmuştur. Türkçe gösterimde ondalık ayırıcı virgüldür. CSV dosyalarındaki ondalık nokta ve veri sütunlarının adları değiştirilmemiştir. Mil hızı için dev/dak ve rpm sayısal olarak eşdeğerdir.
