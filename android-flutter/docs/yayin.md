# Google Play yayın hazırlığı

Google Play'de uygulama kaydı oluşturulmadı ve bu proje Play'e gönderim yapmaz. Yerel deneme APK'sı, Play'e gönderilecek AAB yerine geçmez.

## Uygulama bilgileri

- Ad: Staj Defteri
- Paket kimliği: `com.sanlibrk.stajdefteri`
- Sürüm: `1.0.0` / `versionCode 1`. Play'e her sonraki yüklemede sürüm kodu artırılmalıdır.
- Mağaza dili: Türkçe
- Önerilen kategori: Eğitim
- Önerilen fiyat: Ücretsiz
- Kısa açıklama: Staj günlüğünü ve fotoğraflarını kaydet, düzenlenebilir Word belgesi oluştur.

**Tam açıklama taslağı**

Staj bilgilerini tek yerde tut, gün gün ne yaptığını kaydet ve staj raporunu düzenlenebilir bir Word belgesine dönüştür.

- Öğrenci, okul ve staj yeri bilgilerini kaydet.
- Her günlük kaydında yaptıklarını, yöntemini, sonucu ve öğrendiklerini ayrı alanlara yaz. Ses kaydı ekle ve cihazda çevrim dışı metne dönüştür. Desteklenen telefonlarda canlı konuşmayı da metne çevirip düzenleyebilirsin.
- Kısa not ve düzenlenebilir konuşma dökümünden Word’e girecek günlük taslağını önizle ve onayla.
- Albümünden fotoğraf seç veya kamerayla çek; her fotoğrafa ayrı açıklama ekle.
- Günlükleri yeniden aç, düzenle veya sil.
- Kapaklı ve tarihlere göre düzenlenen Word belgesini cihazına kaydet ya da paylaş.

Staj Defteri çevrim dışı çalışır ve hesap açmanı istemez. Oluşturulan belge genel bir staj raporudur; üniversitenin kendi resmî şablonu yerine geçmez.

## AAB oluşturma

1. Hesap sahibinin yükleme anahtarını güvenli yerde oluştur veya mevcut Play yükleme anahtarını kullan. Yeni anahtar gerekiyorsa, bir özel klasörde JDK'daki `keytool -genkeypair -v -keystore upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000` komutunu çalıştır. Anahtar ve parolalar GitHub'a, sohbet geçmişine veya arşive konmamalı.
2. `android/key.properties.example` dosyasından ayrı bir `android/key.properties` oluşturup dört değeri doldur. `storeFile`, `android/` dizinine göre bir yol veya mutlak yol olabilir. Şifreler dosyada düz metindir; yalnızca sahibinin erişebildiği yerde sakla. Bu dosya ve anahtarlar Git tarafından yok sayılır. Uygulama release derlemesinde debug imzasına dönmez.
3. Bu uygulamaya özgü herkese açık, giriş gerektirmeyen gizlilik politikası adresini doğrula. Play Console'a aynı adresi gir; uygulamada **Gizlilik** ekranında açıldığını kontrol et. Destek bağlantısı gerekiyorsa doğrulanmış adresini aynı derlemede ekle.
4. Modeli hazırladıktan sonra kendi gerçek adreslerinle çalıştır:

   ```sh
   bash tool/prepare-offline-model.sh
   flutter analyze
   flutter test
   flutter build appbundle --release \
     --dart-define=STAJ_PRIVACY_POLICY_URL=https://GIZLILIK-ADRESIN \
     --dart-define=STAJ_SUPPORT_URL=https://DESTEK-ADRESIN
   ```

5. `build/app/outputs/bundle/release/app-release.aab` dosyasını uygun Play Console test kanalına yükle, onay ve gerekli hesap/test koşulları sağlanmadan üretime gönderme. Sahip hesabı, Play App Signing, mağaza iletişim bilgisi, ekran görüntüleri, içerik derecelendirmesi ve Veri Güvenliği formu Play Console tarafında tamamlanır.

Yerel ses kayıtları, fotoğraflar ve Word belgeleri uygulama tarafından bir sunucuya yüklenmez. Canlı konuşma tanıma yalnızca Android’in çevrim dışı tanıyıcısıyla çalışır; destek yoksa çevrim içi tanıyıcı kullanılmaz. Kullanıcı Android paylaşım ekranında dosya göndermeyi seçerse, alıcı uygulama kendi koşullarını uygular. Play'deki beyanı son, imzalı sürümün gerçek işleyişi ve birleştirilmiş manifesti ile karşılaştır; bu doküman formun gönderildiği anlamına gelmez.

[Flutter Android imzalama](https://docs.flutter.dev/deployment/android#sign-the-app) · [Google Play inceleme hazırlığı](https://support.google.com/googleplay/android-developer/answer/9859455) · [Veri Güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469)


## GitHub üzerinden inceleme AAB’si

`Android Play review candidate` yalnızca elle çalışır; **Google Play’e yükleme veya yayınlama yapmaz**. Normal Android test akışında hiçbir imzalama bilgisi kullanılmaz. İnceleme iş akışı, imzalı AAB’yi herkese açık artefakta dönüştürmemek için **yalnızca özel bir GitHub deposunda** çalışır. Kamuya açık depoda yukarıdaki yerel imzalama yolunu kullanın.

1. GitHub Settings → Environments altında `play-review-signing` oluşturun. Bu ortamı yalnızca güvenilen yayın dalına bağlayın; hesabınız destekliyorsa gözden geçirme koruması da ekleyin. Depo değişkenlerine doğrulanmış herkese açık `STAJ_PRIVACY_POLICY_URL` ve `STAJ_SUPPORT_URL` adreslerini girin.
2. Yükleme anahtarı dosyasının Base64 karşılığını ortamın `STAJ_PLAY_UPLOAD_KEYSTORE_BASE64` sırrına, depo parolasını `STAJ_PLAY_UPLOAD_STORE_PASSWORD`, anahtar parolasını `STAJ_PLAY_UPLOAD_KEY_PASSWORD`, anahtar adını `STAJ_PLAY_UPLOAD_KEY_ALIAS` sırlarına **GitHub arayüzünden** kaydedin. Değerleri depoya, sohbet veya iş kaydına yapıştırmayın. Play App Signing kullanılıyorsa uygulama imzalama sertifikasını değil, yükleme sertifikasını kullanın.
3. `play-review-signing` ortam değişkeni `STAJ_PLAY_UPLOAD_CERT_SHA256` için anahtarın **herkese açık sertifika** parmak izini girin; `keytool -list -v -keystore /yerel/yol/yukleme.jks -alias upload` ile doğrulayın. Bu değer parola değildir.
4. GitHub Actions’dan iş akışını güvenilen kod dalında çalıştırın. İmza aşamasında Gradle veya üçüncü taraf derleme kodu çalıştırılmaz. İmzalı AAB ve `SHA256SUMS` yalnızca test, manifest, imza ve sertifika kontrolleri geçince çıkar. `staj-defteri-unsigned-intermediate` **yükleme dosyası değildir**.
5. Ayrı Android CI işinde emülatör adımı ve gerçek emülatör ekran görüntüsü artefaktını doğrulayın. Ekran görüntüleri sentetik kayıt içerir ve fiziksel cihaz kullanmaz. Mağazaya yalnızca görev gerçekten üretmişse bunları yükleyin.

## Veri Güvenliği inceleme notu

- Hesap, reklam, analitik, arka plan mikrofonu, özel sunucu veya geniş medya dosyası erişimi yoktur. Android’in dosya, fotoğraf ve paylaşım seçimleri kullanıcının eylemiyle açılır.
- Uygulamanın işlettiği öğrenci/okul bilgileri, günlük metinleri, fotoğraflar, mikrofon kayıtları ve dökümler cihazda kalır. Çevrim dışı kayıt çözümleme uygulamayla gelen Vosk/Apache 2.0 Türkçe modelini kullanır; canlı dikte ise desteklenen Android çevrim dışı API’sidir. Varsayılan çevrim içi tanıyıcıya geri dönüş yoktur.
- Word çıktısına yalnızca onaylı metin ve fotoğraf açıklamaları girer; ses dosyası girmez. Sistem paylaşımı hedefini kullanıcı seçer. Bu uygulamanın bir başvuru beyanı değildir: son imzalı AAB’nin birleştirilmiş manifestini ve cihaz üstündeki fiilî işleyişini kontrol eden hesap sahibi Play Console formunu doldurur.
- Android mağaza ekranları, içerik derecelendirmesi ve Data Safety formu Play Console’da onaylanmadan incelemeye gönderilmemelidir. Kişisel hesapta üretim erişimi için Play’in ayrıca koşulları varsa ilgili Console ekranı esas alınır.
