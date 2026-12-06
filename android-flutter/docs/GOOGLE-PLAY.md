# Staj Defteri: Android yayın kontrolü

İlk hedef: ücretsiz Staj Defteri 1.0.0 (1). Paket kimliği: `com.sanlibrk.stajdefteri`. Hedef Android API 36. Uygulama, Apple kaynaklarından bağımsızdır.

- Google Play Console’da yeni uygulama kaydı aç; temel dil Türkçe, ücret ücretsiz. Eğitim kategorisini gözden geçir. Play App Signing kullan; yalnız sahibin elindeki yükleme anahtarıyla AAB imzala.
- Önerilen kısa açıklama: **Staj günlerini ve fotoğraflarını kaydet, düzenlenebilir Word raporu oluştur.**
- Önerilen açıklama: **Staj Defteri ile birden fazla stajı ayrı ayrı takip et. Günlük çalışmalarını ve öğrendiklerini yaz, fotoğraflara açıklama ekle. Dilediğinde tarih sırasına göre düzenlenmiş ve Word’de düzenlenebilen bir DOCX dosyası oluştur. Kayıtların cihazında tutulur ve uygulamanın temel işlevleri çevrimdışı çalışır. Word çıktısı bir hazırlık belgesidir; üniversitenin zorunlu şablonunun yerine geçmez.**
- Üretim için çalışan HTTPS gizlilik ve destek sayfaları belirle. Gizlilik metnini kesin paketle karşılaştır: uygulama içi hesap ya da sunucu yok, kayıtlar cihazda; paylaşım kullanıcı seçimiyle dışarıya kopya çıkarır. Google Play Veri Güvenliği beyanını yalnız imzalı sürüm ve bağımlılıklar doğrulandıktan sonra gönder.
- Gerçek Android’de albüm ve kamera izinlerini, açıklamaları, dosya seçiciyle kayıt ve paylaşımı, TalkBack’i ve çevrimdışı yeniden açmayı doğrula. Ekran görüntülerinde yalnız sentetik veri kullan.
- Hesap türüne göre kapalı test, cihaz doğrulaması ve üretim erişimi koşullarını karşıla. GitHub test APK’sı Google Play yayını değildir.

[Play Console hesap kurulumu](https://support.google.com/googleplay/android-developer/answer/6112435?hl=tr) · [Yeni kişisel hesaplarda kapalı test](https://support.google.com/googleplay/android-developer/answer/14151465?hl=tr)
