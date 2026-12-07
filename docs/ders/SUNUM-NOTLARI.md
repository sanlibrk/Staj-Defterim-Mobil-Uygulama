# Staj Defterim — sınıf sunumu için konuşmacı notları

39 slaytlık PDF, baştan sona okunabilen süreç dökümüdür. 10–12 dakikalık sınıf sunumunda 1, 3, 6, 8, 12, 15, 21, 23, 26, 28, 29, 30, 31, 32, 34, 35 ve 38. slaytları gösterip diğerlerini soru sırasında açabilirsiniz. Süre sunum önerisidir.

## 1–5: Problem ve ürün kararı
- Sunuma şu soruyla başlayın: Stajın sonunda her fotoğrafı ve kısa notu doğru tarihle eşleştirmek ne kadar kolay? Bu projede çözüm, veriyi sonradan hatırlamaya çalışmak yerine oluştuğu gün kaydetmekti.
- Ürünün temel kabul ölçütlerini iki işlem üzerinden açıklayın: günlük, fotoğrafın bağlamını korur; rapor, düzenlenebilir Word dosyası üretir. Bu bir performans veya kullanıcı memnuniyeti araştırması değildir.
- Birinci sürüm Türkçe, ücretsiz, reklamsız ve hesapsızdır. Android sürümü ayrı bir çalışma, İngilizce arayüz ve reklam ise sonraki sürüm planıdır.

## 6–14: Uygulama ve mimari
- SwiftUI ekranlarının çekirdeğe neden ayrı bir sorumluluk verdiğini gösterin. Form, dosya sistemi davranışı ve Word üretimi aynı katmana yığılmadı.
- Kullanıcı gözünden kaydetme sınırını anlatın: staj ve günlük değişiklikleri kaydetme ile kalıcılaşır; Word dosyası bağımsız bir çıktıdır. Word’deki bir değişiklik uygulamayı güncellemez.
- Tarih, fotoğraf ve kayıt bütünlüğünü örnekleyin. Fotoğraf ayrı yerde tutulsa bile açıklaması ve günü raporda bir araya gelir. Veri yazımında eski geçerli kayıt, yeni işlem başarıyla tamamlanmadan değiştirilmez.
- Sesli not isteğe bağlıdır. Türkiye Türkçesi dökümü yalnız desteklenen cihazda yerel çalışır; internet üzerindeki tanımaya geçilmez. Taslakta metin öğrenci tarafından denetlenir; ham ses, Word dosyasına gömülmez.
- Sentetik DOCX görselini açın. Çıktının sadece bir önizleme olmadığını, Word’de açılıp metin değiştirildikten sonra yeniden açıldığını belirtin.

## 15–18: Doğrulama ve bulut derleme
- Birim/çekirdek testleri, arayüz simülatörü, gerçek Word ve fiziksel cihaz farklı soruları cevaplar. Başarılı simülatör, fiziksel kamera ve mikrofon davranışını kanıtlamaz.
- Yerel Mac yerine GitHub Actions macOS çalıştırıcısı kullanıldı. CI başarısı derlemenin gerçekleştiğini, dağıtım imzası ise özel yayın hedefiyle eşleşmeyi gösterir. Arşivden imzalı IPA’ya geçişi bu ayrımla anlatın.
- iPhone 16’da sonraki gözlem gerçekleşti; iPad ve erişilebilirlik testlerinin tamamlandığı sonucunu çıkarmayın.

## 19–23: İlk başvuru
- Eğitim kategorisi, Türkçe açıklama, ücretsiz dağıtım, 4+ yaş derecelendirmesi, gizlilik ve destek bağlantıları, iPhone/iPad mağaza görselleri, inceleme notu. İlk sürümde hesaba gerek olmadığı için demo hesabı yok.
- Dört ayrı eşiği tek cümleyle ayırın: imzalı IPA teslimi, paketin Apple’da işlenmesi, derlemenin 1.0 sürümüne bağlanması ve Submit for Review ile gerçek başvuru.
- SDK bildirimi ileri tarihli geçiş uyarısıydı; 2.1 geri dönüşünün nedeni değildir. Minimum işletim sistemi hedefi ile derleme SDK’sının neden farklı ölçüler olduğunu açıklayın.

## 24–36: 2.1 vaka incelemesi
- Apple ilk başvuruda fiziksel cihaz ekran kaydı ve yedi kalemde ek bilgi istedi. Kaydın açılışla başlamasını ve normal kullanım akışını göstermesini ayrı ölçütler olarak sunun. Simülatör ekran görüntüleri mağaza görseli olarak hazırlanmıştı; bu yeni talebi karşılamaz.
- Yedi kalemi sırayla açıklayın: (1) fiziksel kayıt; (2) amaç, hedef kitle ve sorun; (3) kurulum ve erişim; (4) kullanılan hizmet/çerçeveler; (5) bölgesel farklılıklar; (6) düzenlemeye tabi faaliyet veya korumalı üçüncü taraf materyali; (7) uygulama içi satın alma. Hesap ve herkese açık içerik akışları bu üründe yok.
- TestFlight iç test grubundaki panel durumu ile davetin gelen kutusuna teslimi farklı sinyallerdir. Ardından fiziksel iPhone Apple Developer hesabına kaydedildi. Mevcut dağıtım sertifikalarına dokunulmadı.
- Ayrı Apple Development sertifikası, uygulama kimliği ve tek kayıtlı iPhone’a yetkili profil kullanıldı. Derleme numarası ve uygulama kodu aynı kaldı; yalnız geliştirme kopyasının imza ve kurulum bağlamı değişti. Bir sertifikanın özel anahtarını, cihaz kimliğini veya profili göstermeyin.
- Windows’ta USB bağlantısına güven verildi, Apple Aygıtları bağlantıyı gördü ve MSYS2 UCRT64 üzerinde ideviceinstaller çalıştırıldı. Komut/dosya hatasında önce aracın varlığı ve yerel IPA konumu ayrı ayrı sınandı. Dosya İndirilenler’e alındıktan sonra telefonda uygulama simgesi görüldü.
- Telefonda Geliştirici Modu açıldı, yeniden başlatıldı ve cihaz üstünde doğrulandı. Staj Defterim’in ana ekranı ancak bundan sonra fiziksel cihazda açıldı. Bu adım müşterilerin App Store kurulumunun parçası değildir.
- Kayıtta iPhone Denetim Merkezi’nden kayıt açıldı, uygulama çalıştırıldı, örnek staj ve günlük oluşturuldu. Yazı, cihaz üstündeki Türkçe ses dökümü, kamera fotoğrafı, taslak ve Word üretimi gösterildi. Bu bir tam cihaz matrisi testi değildir.
- İlk kayıt özel bilgileri de gösterdiği için Apple’a gitmedi. İkinci kayıttan paylaşım önerileri görünmeden biten 2 dakika 21 saniyelik inceleme kopyası üretildi. Özgün dosyalar kısıtlı kaldı. Sınıfta sentetik Word örneğini kullanın; özel video veya bildirim görüntüsü göstermeyin.
- App Review yazışmasında yedi maddelik İngilizce yanıt ve MP4 göründü. Aynısı sürümün inceleme notuna ve ekine kaydedildi. Update Review, Ready for Review ve Resubmit to App Review sırasından sonra Waiting for Review doğrulandı.
- Yeniden gönderim sonucunu “Apple başvuruyu aldı” diye ifade edin. Bu sürümün onaylandığı, yayımlandığı veya App Store’dan indirilebilir olduğu sonucunu çıkarmayın.

## 37–39: Sonuç ve kaynaklar
- Sonuçta üç sınırı vurgulayın: öğrencinin verisi cihazda kalır, teslim belgesi düzenlenebilir, mağaza durumu somut panel adlarıyla raporlanır.
- Soru gelirse dört ayrımı örnekleyin: simülatör / fiziksel cihaz; dağıtım / geliştirme imzası; dosya yükleme / inceleme başvurusu; onay / yayın.
- Doğrulama kesimi: 7 Aralık 2026, yeniden gönderim sonrası Waiting for Review. Daha sonraki bir sunumda güncel durumu ayrıca kontrol edin.

## Kaynaklar
- [Staj Defterim yayın günlüğü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/ders/YAYIN-DURUMU.md)
- [App Review Guidelines 2.1](https://developer.apple.com/app-store/review/guidelines/#app-completeness)
- [Apple Developer: Geliştirici Modu](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
- [Apple: App Review mesajına yanıt](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/reply-to-app-review-messages/)
- [Apple: İnceleme durumları](https://developer.apple.com/help/app-review/after-submitting-for-review/review-status/)
