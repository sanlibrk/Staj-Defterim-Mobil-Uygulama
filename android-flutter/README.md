# Staj Defteri — Flutter / Android

Bu, iOS Staj Defteri'nin ayrı Android uygulamasıdır. Referans sürüm `b28de7c1851e17b5540a91008943b52f0b310671 (iOS 1.0 Build 3)`. Apple projesinde, Xcode ayarlarında veya Apple hesabında değişiklik yapılmaz.

## Kurulum ve doğrulama

Doğrulanan araç zinciri Flutter 3.50.2 / Dart 3.14.2, JDK 21 ve Android SDK Platform 35 ve 36, NDK 28.2.13676358 ve proje bağımlılıklarının istediği Android CMake paketleri. Android paket kimliği `com.sanlibrk.stajdefteri`.

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d <Android cihazı veya emülatörü>
    flutter test integration_test/journal_android_test.dart -d <Android cihazı veya emülatörü>

Geliştirme APK'sı: `flutter build apk --debug`. Android cihazını bağladıktan sonra `adb install -r build/app/outputs/flutter-apk/app-debug.apk`. Bu çıktı Google Play imzalı değildir. Google Play için [yayın ve yükleme anahtarı adımlarını](docs/yayin.md) izleyin; anahtar ve parolalar kaynak koduna eklenmez.

Üretimde doğrulanmış HTTPS adresleri kullanılacaksa, derlemede `--dart-define=STAJ_PRIVACY_POLICY_URL=https://… --dart-define=STAJ_SUPPORT_URL=https://…` verilir. Sağlanmazsa doğrulanmamış bağlantı gösterilmez.

## Davranış

- Türkçe staj bilgileri, tarih seçimi ve doğrulama; birden fazla staj; gün bazında dört düzenlenebilir günlük alanı. Aynı stajda aynı güne iki ayrı giriş kaydedilmez.
- Günlük başına en fazla 10 adet, her biri 60 saniyelik yerel ses kaydı: başlat, durdur, iptal et, oynat, duraklat veya kaldır. Mikrofon yalnızca seçtiğiniz işlemde kullanılır; uygulama arka plana geçince kayıt biter. Günlüğü/stajı silmek bağlı sesleri de siler. Ses dosyaları Word’e gömülmez.
- **Konuş ve yaz (çevrim dışı)** seçeneği, Android 12+ cihazdaki Türkçe çevrim dışı konuşma modeliyle canlı konuşmayı metne çevirir. Döküm düzenlenebilir. Cihazda gerekli model/hizmet yoksa uygulama buluta geçmez; kısa not yazma ve yerel ses kaydı çalışmaya devam eder. Kayıtlı ses dosyası ayrı Türkçe metne dönüştür düğmesiyle işlenir. Android 13+ ve Türkçe çevrimdışı dosya tanıyıcısı gereklidir. Desteklenmeyen hizmetin normal canlı tanıma sonucu kabul edilmez; kayıt korunur, metin elle düzenlenebilir.
- **Günlük taslağı oluştur**, kısa not ve düzenlenmiş dökümü mevcut yazının yanında gösterir. Önizlemeyi onaylamadan günlük metni değişmez; yeni bilgi üretilmez. Dört günlük alanı da ayrı notlarla düzenlenebilir; ses notlarının metni Ne yaptım alanına eklenir. Fotoğraf açıklamaları önizlemede ayrı gösterilir ve Word’de görsellerin altında kalır.
- Birden fazla fotoğraf seçme, kamera uygulamasıyla çekim, açıklama yazma ve silme. Fotoğraf aktarma sırasında Android işlemi sonlandırırsa, uygulama yeniden açıldığında taslak ve seçiciden kurtarılabilen dosyalar geri yüklenir.
- Özel cihaz depolaması, çevrim dışı kullanım, en iyi gayretle uygulama yedeklerinin dışlanması, başarılı silmelerden sonra sahipsiz fotoğrafları temizleme. Fotoğraflar içe alınırken EXIF konum bilgisi dahil metadata aktarılmaz.
- Düzenlenebilir gerçek DOCX paketinde tüm staj veya seçilen tek gün (ayrı dosya adı, kapaksız gün düzeni); tüm staj halinde kapak, tarih sırasına göre yeni sayfadan başlayan günlükler, 11 punto Calibri, fotoğraflar ve açıklamaları. Sistem paylaşım ekranı ve ayrıca Android belge seçicisiyle yerel kayıt. DOCX dışarı aktarılan bir kopyadır; içe aktarılan bir yedek veya üniversiteye özel resmî şablon değildir.
- iOS gruplanmış ekran akışı, düğme metinleri, açık/koyu görünüm ve uygulama ikonu korunur. Android geri düğmesi, tarih seçici, kamera, erişilebilir silme menüsü, paylaşım ve Kaydet diyalogları Android bileşenleridir; sistem arayüzleri iOS ile piksel piksel aynı değildir.
- Platforma göre değişen kamera izinleri, bulut fotoğraf sağlayıcıları, TalkBack ve farklı üreticilerin dosya uygulamaları fiziksel cihazlarda ayrı doğrulanmalıdır.

Bütün örnek test verileri sentetiktir. Projede gerçek staj kaydı veya uygulama mağazası parolası bulunmaz.

## Fiziksel Android cihazında son kontrol

1. Uçak modunda iki ayrı tarihli günlük oluşturun; uygulamayı kapatıp açınca metinleri ve fotoğrafları tekrar kontrol edin.
2. Albümden iki fotoğraf seçin, bir fotoğrafı kamerayla ekleyin, farklı açıklamalar yazın. Seçiciyi iptal ve izin kısıtlaması durumunda da deneyin.
3. **Word belgesi oluştur → Cihaza kaydet** ile dosyayı Android dosya seçicisinden kaydedin. Word’de düzenleyip tekrar açın. Ardından paylaşım ekranını ayrı deneyin.
4. Telefon ve tablet boyutunda, yatay görünümde, büyük yazıyla ve TalkBack açıkken ekleme, düzenleme ve silmeyi kontrol edin.

5. Mikrofon iznini reddedip yazılı taslağın hâlâ çalıştığını, ardından izin verip kısa bir kayıt alarak durdurma/oynatma/duraklatma/dosya silmeyi kontrol edin. Ses kaydı açıkken uygulamayı arka plana alın ve kaydın durduğunu doğrulayın.
6. Türkçe çevrim dışı konuşma modeli olan Android 12+ bir cihazda uçak modunda **Konuş ve yaz**ı kullanın. Dökümü düzenleyip taslağı inceleyin, yalnızca istediğiniz metni uygulayın. Dil modeli bulunmayan bir cihazda yazılı not seçeneğinin kullanılabildiğini doğrulayın.

## Windows hızlı gösterim

Android Studio Device Manager ile Android emülatörünü açın. PowerShell terminalini android-flutter klasöründe açıp:

```powershell
flutter pub get
flutter devices
flutter run -d <emülatör kimliği>
```

APK: `flutter build apk --debug`. Emülatör listelenmiyorsa tamamen açılmasını bekleyip `flutter devices` komutunu tekrar çalıştırın.
