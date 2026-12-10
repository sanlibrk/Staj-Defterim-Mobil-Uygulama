# Staj Defterim · Geliştirme dalları

Bu sayfa kaynak kodu ve planlanan geliştirmeleri açıklar. [iOS App Store’a gönderilen sürüm ve özellikleri](../README.md) ile karıştırılmamalıdır.

| Kaynak | İçerik ve doğrulama |
| --- | --- |
| iOS, `main` | Varsayılan dalda temel SwiftUI istemcisi ve ders belgeleri bulunur. Bu dal tek başına App Store’a gönderilen sesli günlük kaynaklarını içermez. |
| iOS, `ios/app-store-review` | [App Store 1.0 (1) kaynak adayı: `62f198b`](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809). SwiftUI, yerel sesli notlar, desteklenen cihazlarda cihaz üzerinde Türkçe ses dökümü, günlük taslağı ve Word çıktısı. |
| iOS, `ios/first-update-daily-docx` | [Derleme 3 kaynak adayı: `b28de7c`](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/b28de7c1851e17b5540a91008943b52f0b310671). Tek günlük DOCX ve doğal iOS klavye hareketi. Apple 10 Aralık 2026’da 1.0 (3) başvurusunu onayladı; [Türkiye App Store](https://apps.apple.com/tr/app/staj-defterim/id6843823793) ve Ready for Distribution doğrulandı. |
| Android, `main` | [Flutter temel sürümü 1.0.0 (1)](../android-flutter/README.md): Android 7.0+, yerel günlük ve fotoğraf, ses kaydı, desteklenen Android 12+ cihazlarda canlı çevrim dışı Türkçe dikte, taslak ve DOCX. 14 otomatik test ve bir deneme APK’sı belgelenmiştir. |
| Android, `android/play-store-review` | [Ayrı Play adayı: `12a2121`](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/12a2121362aa842b8a0097c20db9e678f3d786eb/android-flutter). Temel akışlara kayıtlı sesi cihazda çevrim dışı çözümleme ekler. [Adayın yayın hazırlığı](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/12a2121362aa842b8a0097c20db9e678f3d786eb/android-flutter/docs/yayin.md) vardır, Google Play yayını doğrulanmadı. |

## Planlanan güncelleme: seçilen günü Word’e aktarma

Kullanıcı **Word’e aktar** seçeneğinde kaydedilmiş bir günü veya tüm stajı seçebilir. Tek gün yalnız o güne ait metni, fotoğrafları ve açıklamaları içerir; kapaklı toplu seçenek korunur. Bu özellik ilk 1.0 (1) paketinde yoktu; 10 Aralık’ta incelemeye gönderilen 1.0 (3) paketinde var. [Yayın durumu](ders/YAYIN-DURUMU.md).