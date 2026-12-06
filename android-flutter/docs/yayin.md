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
- Her günlük kaydında yaptıklarını, yöntemini, sonucu ve öğrendiklerini ayrı alanlara yaz. Ses kaydı ekle veya desteklenen cihazlarda canlı Türkçe konuşmayı çevrim dışı metne dönüştürüp düzenle.
- Kısa not ve düzenlenebilir konuşma dökümünden Word’e girecek günlük taslağını önizle ve onayla.
- Albümünden fotoğraf seç veya kamerayla çek; her fotoğrafa ayrı açıklama ekle.
- Günlükleri yeniden aç, düzenle veya sil.
- Kapaklı ve tarihlere göre düzenlenen Word belgesini cihazına kaydet ya da paylaş.

Staj Defteri çevrim dışı çalışır ve hesap açmanı istemez. Oluşturulan belge genel bir staj raporudur; üniversitenin kendi resmî şablonu yerine geçmez.

## AAB oluşturma

1. Hesap sahibinin yükleme anahtarını güvenli yerde oluştur veya mevcut Play yükleme anahtarını kullan. Yeni anahtar gerekiyorsa, bir özel klasörde JDK'daki `keytool -genkeypair -v -keystore upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000` komutunu çalıştır. Anahtar ve parolalar GitHub'a, sohbet geçmişine veya arşive konmamalı.
2. `android/key.properties.example` dosyasından ayrı bir `android/key.properties` oluşturup dört değeri doldur. `storeFile`, `android/` dizinine göre bir yol veya mutlak yol olabilir. Şifreler dosyada düz metindir; yalnızca sahibinin erişebildiği yerde sakla. Bu dosya ve anahtarlar Git tarafından yok sayılır. Uygulama release derlemesinde debug imzasına dönmez.
3. Bu uygulamaya özgü herkese açık, giriş gerektirmeyen gizlilik politikası adresini doğrula. Play Console'a aynı adresi gir; uygulamada **Gizlilik** ekranında açıldığını kontrol et. Destek bağlantısı gerekiyorsa doğrulanmış adresini aynı derlemede ekle.
4. Kendi gerçek adreslerinle çalıştır:

   ```sh
   flutter analyze
   flutter test
   flutter build appbundle --release \
     --dart-define=STAJ_PRIVACY_POLICY_URL=https://GIZLILIK-ADRESIN \
     --dart-define=STAJ_SUPPORT_URL=https://DESTEK-ADRESIN
   ```

5. `build/app/outputs/bundle/release/app-release.aab` dosyasını uygun Play Console test kanalına yükle, onay ve gerekli hesap/test koşulları sağlanmadan üretime gönderme. Sahip hesabı, Play App Signing, mağaza iletişim bilgisi, ekran görüntüleri, içerik derecelendirmesi ve Veri Güvenliği formu Play Console tarafında tamamlanır.

Yerel ses kayıtları, fotoğraflar ve Word belgeleri uygulama tarafından bir sunucuya yüklenmez. Canlı konuşma tanıma yalnızca Android’in çevrim dışı tanıyıcısıyla çalışır; destek yoksa çevrim içi tanıyıcı kullanılmaz. Kullanıcı Android paylaşım ekranında dosya göndermeyi seçerse, alıcı uygulama kendi koşullarını uygular. Play'deki beyanı son, imzalı sürümün gerçek işleyişi ve birleştirilmiş manifesti ile karşılaştır; bu doküman formun gönderildiği anlamına gelmez.

[Flutter Android imzalama](https://docs.flutter.dev/deployment/android#sign-the-app) · [Google Play inceleme hazırlığı](https://support.google.com/googleplay/android-developer/answer/9859455) · [Veri Güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469)
