# Staj Defterim 1.0 · Yayın günlüğü

Bu sayfa ilk iOS sürümünün doğrulanmış yayın adımlarını kaydeder. Ders raporu ve sunum, sürecin **7 Aralık 2026** tarihli görünümünü belgeler. iOS 1.0 (1) özellikleri [depo ana sayfasında](../../README.md), diğer kaynak dalları [geliştirme belgesinde](../GELISTIRME-DALLARI.md) gösterilir.

| Aşama | Doğrulanan durum |
| --- | --- |
| Sürüm adayı | iOS 1.0 (1), Türkçe, ücretsiz, reklamsız; iOS/iPadOS 17+. [İnceleme adayının kaynak kodu](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809) (`ios/app-store-review` dalı). |
| Derleme | [GitHub Actions macOS arşivi](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47722447706) tamamlandı. |
| İmzalama ve yükleme | İmzalı paket App Store Connect’e teslim edildi; derleme 1, sürüm 1.0 ile eşleştirildi. |
| Yükleme uyarısı | **ITMS-90725** SDK uyarısı, bu paketin teslimini engellemedi. Bir sonraki yüklemeden önce [güncel SDK koşulları](https://developer.apple.com/news/upcoming-requirements/) yeniden kontrol edilmelidir. |
| İnceleme başvurusu | **7 Aralık 2026**: App Store Connect bir öğe gönderildiğini ve uygulamanın **Waiting for Review** durumunda olduğunu gösterdi. |
| İlk değerlendirme | **7 Aralık 2026:** İlk incelemede Apple, **2.1 – Information Needed** kapsamında gerçek iPhone ekran kaydı ve ek açıklama istedi. İlk gönderim onaylanmadı. |
| Fiziksel aygıt oturumu | iPhone 16, USB üzerinden Windows’tan aygıta özel geliştirme imzasıyla kuruldu. Geliştirici Modu onaylandı. Açılış, günlük, kamera, Türkçe ses dökümü ve Word belgesi üretimi gerçek aygıtta gösterildi. |
| 2.1 yanıtı ve yeniden gönderim | **7 Aralık 2026, yaklaşık 23:28 TSİ:** Fiziksel video ve yedi maddelik yanıt inceleme mesajına ve App Review Information alanına eklendi. Aynı 1.0 (1) yeniden gönderildi; **Waiting for Review** doğrulandı. |
| Mağazada yayımlanma | Henüz doğrulanmadı; başvurunun gönderilmesi mağazada erişilebilir olduğu anlamına gelmez. |

**Son doğrulanan App Store Connect durumu:** 7 Aralık 2026’da yeniden gönderim sonrası **Waiting for Review**. Daha yeni inceleme kararı veya herkese açık yayın bu kayıtla doğrulanmış değildir. Ayrıntılı yöntem ve kurulum deneyimi [vaka incelemesinde](PROJE-SURECI.md).

**Doğrulama sınırı:** Otomatik testler, simülatörler ve Word çıktısı tüm aygıt veya izin kombinasyonlarını kapsamaz. Fiziksel kaydın gösterdiği işlevler tabloda sınırlandırılmıştır. Google Play yayını bu teslimin dışında tutuldu.

Apple kaynakları: [Yükleme](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/) · [İncelemeye gönderim](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app) · [Durumlar](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-submission-statuses) · [Yayın seçenekleri](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/select-an-app-store-version-release-option/).
