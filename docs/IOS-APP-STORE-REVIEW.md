# Staj Defteri: App Store inceleme dosyası

- Platform iOS/iPadOS 17+. Bundle ID: `com.sanlibrk.stajdefteri`. Sürüm: 1.0; yüklemede kullanılmamış bir build numarası girin.
- Varsayılan dil Türkçe (Türkiye), kategori önerisi Eğitim, ücret ücretsiz, uygulama içi satın alma ve hesap yok.
- Sürüm yayınlama seçeneği: **Manually release this version**. Derleme yüklemek, App Review’a göndermek ve herkesin erişimine açmak üç ayrı adımdır. Mevcut amaç yalnız incelemeye hazırlamak ve incelemeye göndermektir.
- İzinler: Kamera yalnızca fotoğraf çekme, mikrofon yalnızca ses kaydı, konuşma tanıma seçilen sesin cihazda Türkçe metne çevrilmesi için istenir. Fotoğraf seçici kullanıcının seçtiği dosyaları döndürür. Çevrimdışı Türkçe tanıma yoksa kayıt tutulur ve metin elle düzenlenebilir.
- Üretim uygulamasında kendi sunucumuz, hesap, reklam veya analiz SDK’sı yok. Kullanıcı paylaşımı seçerse DOCX kopyasını kaydettiği yeri veya alıcıyı kendisi belirler. Gizlilik dokümanı ve kesin derleme tekrar kontrol edildikten sonra App Privacy formunda “Data Not Collected” beyanını değerlendir.
- İnceleme için telefon ve iPad görselleri: `ios/app-store-review` dalındaki **iOS App Store screenshots** çalışmasının iki artifaktından yalnız düzgün görüntüleri yükleyin. 6,9 inç iPhone 1320×2868; 13 inç iPad Pro 2064×2752. Gerçek uygulama, kurgusal staj verisi; şeffaflık yok. Sentetik kayıtları test için kullanın.

## Türkçe mağaza metni

- **Ad:** Staj Defteri
- **Altyazı:** Günlük not ve Word raporu
- **Anahtar kelimeler:** staj,defter,günlük,rapor,word,fotoğraf,öğrenci,docx,ses,not

Staj günlerini tek yerde takip et. Kısa notlarını, açıklamalı fotoğraflarını ve ses kayıtlarını günlüklerine ekle. Desteklenen cihazlarda Türkçe ses notunu metne dönüştür ve sonucu düzenle. Günlük taslağını gözden geçirerek kaydet, ardından tarih sırasına göre düzenlenmiş, Word’de düzenlenebilen bir DOCX belgesi oluştur.

Kayıtlar cihazında kalır. Hesap açman gerekmez. Word çıktısı bir hazırlık belgesidir; okulunun zorunlu staj şablonunun yerini almaz.

## App Review notu (İngilizce)

No account or credentials are required. Tap **Staj ekle**, fill out **Ad soyad** and **Staj yeri** with sample values, and tap **Kaydet**. Open the resulting internship and choose **Günlük kayıt ekle**. Enter a sentence in **Ne yaptım** and optionally add a photo. Under **Sesli notlar**, **Ses notu kaydet** requests microphone access and saves audio only on the device. **Türkçe metne dönüştür** requires a compatible on-device Turkish speech recognizer and speech permission. If unavailable, playback and manual transcript entry remain available. **Günlük taslağı oluştur** lets the reviewer preview, edit, and explicitly apply a draft. Save the entry, then choose **Word belgesi oluştur** and **Paylaş veya kaydet**. The DOCX includes the saved text and captioned photos, not the raw audio. Privacy and support links are under **Gizlilik**.

## Mac satın almadan ilk yükleme

1. **Apple hesabı:** App Store Connect’te iOS uygulama kaydını ve açık bundle ID’yi doğrulayın. Apple Developer Program üyeliği, gereken sözleşmeler ve yükleme yetkisi aktif olmalı.
2. **Bağlantılar:** Herkese açık, çalışan HTTPS gizlilik ve destek sayfalarını hazırlayın. GitHub `app-store-upload` ortamında `STAJ_PRIVACY_POLICY_URL`, `STAJ_SUPPORT_URL` ve `APPLE_TEAM_ID` değişkenlerini tanımlayın. İmzalı arşivde bu URL’ler uygulamanın Gizlilik ekranı için doğrulanır.
3. **Sahibin kontrol ettiği imza:** Apple Distribution sertifikası ve özel anahtarını yalnız sahibi olan güvenli ortamda üretin; mevcut bir imza kimliği varsa yeni sertifika gerekmeyebilir. Aynı sertifikayı içeren, açık bundle ID için App Store dağıtım profilini oluşturun. API anahtarı yükleme için uygun yetkili ve ayrı olsun; Apple ID şifresi istenmez. Dosya veya anahtarları sohbet, depo, PR, ekran görüntüsü veya log üzerinden paylaşmayın. Aşağıdaki GitHub Secrets değerlerini yalnız sahibin güvenli erişimiyle tanımlayın:

| GitHub Environment secret | Değer |
|---|---|
| `IOS_DISTRIBUTION_P12_BASE64` | İmza sertifikası ve özel anahtarını içeren şifreli P12 dosyasının base64 değeri |
| `IOS_DISTRIBUTION_P12_PASSWORD` | P12 parolası |
| `IOS_APPSTORE_PROFILE_BASE64` | App Store `.mobileprovision` dosyasının base64 değeri |
| `ASC_API_KEY_P8_BASE64` | Sahibi denetimindeki App Store Connect API `.p8` anahtarının base64 değeri |
| `ASC_KEY_ID` / `ASC_ISSUER_ID` | Takım anahtarı kimliği ve issuer değeri |

4. **Yetki sınırı:** `app-store-upload` ortamının dağıtım dalını yalnız `ios/app-store-review` ile kısıtlayın. İş akışını ve commit’i incelemeden imza anahtarlarını vermeyin. GitHub, `workflow_dispatch` için workflow dosyasının varsayılan dalda da mevcut olmasını ister. Varsayılan dala yalnız bu korumalı iş akışı dosyası eklenebilir; bu, iOS özelliğini veya mevcut kaynak kodunu birleştirmez. Formda `ios/app-store-review` seçin ve tam, doğrulanmış commit SHA’sını girin.
5. **İmzalama ve yükleme:** **Upload signed iOS build (no submission)**, sahibi doğrulanmış dalı seçtiğinde unsigned otomatik testleri tekrar çalıştırır, geçerli App Store profiliyle Xcode Release arşivini imzalar, IPA’yı doğrular ve yükler. İmza, profil ve API anahtarı geçici runner alanından temizlenir. IPA bir GitHub artifact’i olarak yayımlanmaz. Çalışma incelemeye göndermez ve herkese açık duruma getirmez.
6. **İnceleme:** Apple’ın işlediğini doğruladığınız doğru build’i App Store Connect’te sürüme bağlayın. Gizlilik ve destek URL’lerini, yaş sınıfını, içerik hakları ve ihracat beyanlarını, görselleri ve inceleme iletişim bilgilerini kontrol edin. Kullanılabilirlik/yayınlama ayarında manuel yayını seçin; sürümü incelemeye göndermek daha sonra App Store’dan yayımlama yetkisi vermez.

### Doğrulama sınırı

Swift paket testleri, imzasız Release arşivi, iPhone ve iPad simülatörleri ve gerçek arayüz ekran görüntüleri macOS üzerinde doğrulanabilir. Fiziksel mikrofon, iOS cihazındaki Türkçe çevrimdışı tanıma ve imzalı yükleme ancak ilgili cihaz veya onaylı Apple imza malzemesi olduğunda doğrulanır. Fiziksel testin yapılmadığını mağaza notunda gizlemeyin; fiziksel cihaz gerektiren özelliği test edildi diye işaretlemeyin.
