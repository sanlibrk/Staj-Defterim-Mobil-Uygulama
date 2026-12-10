# Staj Defterim: fikirden App Store’da yeniden incelemeye

**Mobil Uygulama Geliştirme dersi · Geliştirme ve yayın vaka incelemesi**  
**Durum kesiti:** 10 Aralık 2026, Türkiye saati · **Yayımlanan sürüm:** iOS 1.0 (3)

Bu sayfa, [akademik rapor](Staj-Defterim-Proje-Raporu.pdf), [ders sunumu](Staj-Defterim-Ders-Sunumu.pdf) ve [yayın günlüğünü](YAYIN-DURUMU.md) tamamlar. Amaç yalnızca bir özellik listesi vermek değil; kararları, uygulamada görülen aksaklıkları ve her aşamada neyin hangi kanıtla doğrulandığını açıklamaktır.

## 1. Problem ve fikir

Staj boyunca alınan kısa notlar, fotoğraflar ve açıklamalar dağınık kalabiliyor. Öğrenci dönem sonunda bunları doğru tarihlere yerleştirmek ve düzenlenebilir bir rapora dönüştürmek için aynı işi yeniden yapıyor. Araştırma sorusu şu: **Öğrenciye kontrolü bırakırken, hesap ve ağ zorunluluğu olmadan günlük girdilerden düzenlenebilir bir Word belgesi üretilebilir mi?**

Hedef kitle staj günlüğü teslim eden öğrenciler. İlk ürün, bir üniversitenin iş yönetim sistemi ya da halka açık içerik paylaşım alanı değildir. Asgari kabul akışı: bir staj oluşturmak, tarihli çalışma kaydetmek, kaydı tekrar açabilmek, fotoğrafı ve açıklamayı doğru güne bağlamak, düzenlenebilir DOCX üretmek. Sürüm Türkçe, ücretsiz ve reklamsız tutuldu. İngilizce ve reklam sonraki sürümden ayrı konular. Flutter Android istemcisi ayrı dizinde; bu App Store başvurusu yalnızca iOS içindir.

## 2. Tasarım ve geliştirme

| Aşama | Karar, gerekçe ve sınır |
| --- | --- |
| Arayüz | SwiftUI ile staj listesi ve günlük editörü; “Ne yaptım / Nasıl yaptım / Sonuç / Öğrendiklerim” alanları. Kamera, seçici ve paylaşım işlemleri kullanıcı eylemiyle başlar. |
| Çevrimdışı veri | Foundation tabanlı Swift çekirdeği; `JournalStore` actor’ı, sürümlü JSON ve ayrı medya. Atomik yazım ve sıralı erişim, başarısız yazımda sağlam kaydı korumaya yardımcı olur. Takvim günü saat diliminden bağımsız bir anlam taşır. |
| Medya ve ses | Fotoğrafın açıklaması günlüğe bağlanır. Kullanıcı isteğiyle ses kaydedilir; desteklenen aygıtta Apple’ın cihaz içi Türkçe konuşma tanıması çalışır. Bulut tanımaya otomatik geçiş yoktur. |
| Taslak | Küçük notlar, fotoğraf açıklamaları ve kabul edilen ses dökümü birlikte ele alınır. Öğrenci taslağı görür, düzeltir ve kendisi uygular. Ham ses Word’e eklenmez. |
| DOCX | Metin WordprocessingML olarak yazılır; görseller paket içine alınır. Kapak ve tarih başına yeni sayfa oluşturulur. DOCX cihazda üretilir ve paylaşım hedefini kullanıcı seçer. |

İzlenebilir kaynaklar: [Swift çekirdeği](../../Sources/StajDefteriCore), [iOS arayüzü](../../Sources/StajDefteriApp), [testler](../../Tests/StajDefteriCoreTests), [App Review’a gönderilen kaynak revizyonu](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809).

## 3. Test ve ilk App Store başvurusu

1. **Çekirdek kontrolleri:** Linux ve macOS’ta belgelenen 7/7 test; kayıt, yeniden açma, düzenleme, silme, yazım hatası, takvim tarihi ve çıktı yapısı. Bu sayı fiziksel aygıt kapsamını göstermez.
2. **Word doğrulaması:** Sentetik kapak ve iki günlük sayfası Windows’ta Word ile açıldı. Fotoğraf ve açıklama incelendi; metin değiştirildi, kaydedildi ve yeniden açıldı.
3. **Derleme ve imza:** Yerel Mac olmadan [GitHub Actions macOS çalıştırıcısı](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47722447706) ile iOS Release arşivi üretildi. Simülatör çalıştırması, imzalı mağaza paketi ve fiziksel aygıt kanıtı farklı aşamalardır.
4. **Mağaza hazırlığı:** Uygulama kimliği, sertifika/profil, sürüm ve derleme numarası eşleştirildi. Türkçe mağaza kaydı, ekran görüntüleri, yaş derecesi, gizlilik ve inceleme ayarları hazırlandı. Ücretsiz fiyat ve manuel yayın ayrı seçimlerdi. SDK uyarısı teslimi engellemedi; yeni yüklemek gerekirse [güncel Apple koşulları](https://developer.apple.com/news/upcoming-requirements/) kontrol edilmelidir.
5. **İlk gönderim:** İşlenmiş imzalı derleme 1 sürüm 1.0’a bağlandı ve Apple’a inceleme için gönderildi. Apple ilk gönderimi onaylamadı; **2.1 – Information Needed** kapsamında fiziksel aygıt videosu ve açıklamalar istedi. Bu, mağaza ekran görüntülerinin beğenilmediği ya da hesap silmenin eksik olduğu anlamına gelmiyordu.

## 4. Geri bildirim ve Windows’la fiziksel cihaz kurulumu

| Gözlem | Karar ve sonuç |
| --- | --- |
| TestFlight, iç testçiyi **Invited** gösterdi; e-posta teslimi yeniden denemede de doğrulanamadı. | Panelde davet görünmesi kurulumu kanıtlamaz. Fiziksel cihazı aynı geliştirici ekibine kaydetme yoluna geçildi. |
| Yeni Apple Distribution sertifikası için kota doluydu. | Diğer uygulamaların sertifikalarına dokunulmadı. Apple Development sertifikası ve yalnızca yetkili iPhone ile bu uygulama kimliğini kapsayan geliştirme profili kullanıldı. Mağaza derlemesi değiştirilmedi. |
| Windows’da önce komut, sonra yerel IPA bulunamadı. | Kurulum aracı ve IPA ayrı kontrol edildi. iPhone USB-C ile bağlı ve kilidi açık tutuldu; bilgisayara güven verildi. Apple Aygıtları bağlantıyı, MSYS2 UCRT64 ve `ideviceinstaller` uygulama kurulumunu sağladı. Dosya Windows’a indirilip doğru konumla komut yeniden çalıştırıldı. |
| Kurulum sonrası iPhone “Geliştirici Modu gerekli” dedi. | Kullanıcı **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** yolunu izledi; yeniden başlatıp ayarı cihazda onayladı. Staj Defterim açıldı. Bu, App Store’dan kurulacak sürümün gereksinimi değildir. |

Genelleştirilmiş tekrar adımı: MSYS2’de `pacman -S --needed mingw-w64-ucrt-x86_64-ideviceinstaller`; sonra araç yolu ile ilgili iPhone’a özel imzalanmış IPA’nın konumunu kontrol et ve yükleyiciyi çalıştır. Kullanılan sürüm `-i` seçeneğini kabul etti; başka sürümlerde `--help` ile doğrulanmalıdır. Geliştirme imzalı paket, ilgili aygıt içindir ve herkese açık dağıtım dosyası değildir.

## 5. İki kayıt ve Apple’a yeniden gönderim

- İlk gerçek kayıt **6 dakika 27 saniye** sürdü. Ana akışı gösteriyordu, ancak öğrenci numarası, özel bildirim ve fotoğraf arşivi de görünüyordu. Apple’a iletilmedi. Kullanıcı ikinci kaydı çekti ve doğrudan mobil ek yönteminin sınırlaması nedeniyle kısıtlı bir Drive klasörüne yükledi.
- İkinci kayıtta açılış, staj ve tarihli günlük, kamera fotoğrafı, Türkçe ses dökümü, düzenlenebilir taslak, kaydetme ve Word belgesinin hazır olması görüldü. App Review için oluşturulan **yaklaşık 2 dakika 21 saniyelik** kopya, paylaşım ekranındaki kişi önerilerinden önce sonlandırıldı. Özgün kaydın sırası değiştirilmedi; video ve özel erişim bilgileri GitHub’a konmadı.
- Apple’a verilen **yedi yanıt**: (1) fiziksel ekran kaydı ve akış, (2) amaç ve hedef kitle, (3) tekrar edilebilir kurulum/kullanım adımları ve hesabın gerekmemesi, (4) cihaz içi işleme ve ilgili Apple çerçeveleri, (5) bölgeler arasında işlev farkı olmaması, (6) düzenlemeye tabi hizmet veya korunan üçüncü taraf içeriği sunulmaması, (7) satın alma ve abonelik olmaması.
- **App Review mesajı** video ekiyle yanıtlandı. Aynı açıklamalar **App Review Information → Notes** bölümüne kaydedildi ve kayıt inceleme eki olarak da eklendi. **Update Review → Resubmit to App Review** sonrasında mevcut **1.0 (1)** için **Waiting for Review** durumu görüldü. Yeni kod derlenmedi; mağaza fiyatı ve yayın yöntemi değiştirilmedi.

## 6. Sınırlar ve alınan ders

Fiziksel iPhone 16’da gözlenen akış, bütün aygıt modellerini veya izin, büyük yazı ve erişilebilirlik kombinasyonlarını kapsamaz. Bir sonraki test turunun ölçütleri ana README’de ayrı tutulur. Yüklenen ikili, inceleme başvurusu, inceleme onayı ve herkese açık yayın birbirine eşit değildir. 7 Aralık’taki Derleme 1 kesitinde onay veya herkese açık yayın doğrulanmamıştı; son durum aşağıdaki Derleme 3 tablosundadır. Benzer kayıtlarda sentetik veri, kapalı bildirimler ve kayıt öncesi kişisel galerinin/önerilen kişilerin ekrana gelmeyeceği bir örnek akış planlanmalıdır.

Kaynaklar: [Apple – İnceleme mesajları](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/reply-to-app-review-messages/) · [Apple – Durumlar](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-submission-statuses) · [Apple – Geliştirici Modu](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device) · [Apple – TestFlight](https://developer.apple.com/testflight/).


## Derleme 1’den Derleme 3’e

Derleme 1’in gerçek iPhone videosu ve yedi maddelik yanıtı, 7 Aralık’taki **2.1** isteminin karşılığıdır. Daha sonraki iş bir kod güncellemesi ve yeni ikili gönderimiydi; 2.1 kaydında Derleme 3 özellikleri gösterilmedi.

| Aşama | Neyi doğruladık? | Neyi söylemiyoruz? |
| --- | --- | --- |
| Derleme 1 | Fiziksel açılış, örnek günlük ve Word üretimi görüntülendi. Aynı ikili 7 Aralık’ta yeniden gönderildi. | Bu video, daha sonraki UX özelliklerinin gerçek cihaz testi değildir. |
| Derleme 2 | Tek günlük DOCX ve belge içeriği kontrol edildi. Kısa formdaki klavye davranışı başarısız oldu. | Derleme 2’ye Apple reddi gelmedi; paket incelemeye gönderilmedi. |
| Derleme 3 | Ek tutamaç olmadan doğal iOS kaydırma etkileşimi ile tek gün/tüm staj Word kapsamı ayrıldı. Güncel simülatör ve belge kontrolleri olumlu. | Gerçek telefonda yeni değişiklikler veya bütün cihaz matrisi doğrulanmış değildir. |
| Apple işlemi | 1.0 (3), 10 Aralık 01.57 TSİ civarı incelemeye gönderildi; 17.09 TSİ’de onay bildirimi geldi. | 17.18 TSİ karşılama e-postasının saatidir; mağazada görünürlüğün kesin başlama saati değildir. |
| Kamuya açık yayın | Panelde **Ready for Distribution** ve Derleme 3, [Türkiye App Store sayfasında](https://apps.apple.com/tr/app/staj-defterim/id6843823793) halka açık ürün kaydı doğrulandı. | 174 bölge ayarı her bölgede kurulumu test ettiğimiz anlamına gelmez. |
| Bölge ayarı | Çin ana karası dışındaki 174 ülkede/bölgede dağıtım seçili. AB için ticari olmayan beyan; Almanya/Fransa tablosu **Available**. | Ülke ayarı yeni paketin halka açıldığı anlamına gelmez. |

Tek günlük aktarımda başka güne ait fotoğraf hiç yüklenmeden yalnızca seçili günün metni ve açıklamalı görselleri işlenir. Kapaklı toplu seçenek korunur. Ayrıntılar [PR #6](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/pull/6), [iOS kontrolü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/48418018320), [yayın günlüğü](YAYIN-DURUMU.md) ve raporun 14. bölümünde yer alır. Android sürümü bu başvurunun parçası değildir ve Google Play’e gönderilmemiştir.
