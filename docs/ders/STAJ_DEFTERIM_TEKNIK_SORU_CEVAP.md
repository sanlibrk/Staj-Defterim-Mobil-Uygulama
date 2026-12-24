# Staj Defterim — teknik soru ve cevaplar

**88 soru · 24 Aralık 2026 · akademik çalışma rehberi**

iOS 1.0 (3) kaynak b28de7c; ayrı Flutter Android edisyonu.

Kılavuz, gerçek kaynak kodu, uygulama mimarisi, kullanım akışı, doğrulama ve Apple yayın süreci üzerine sözlü teknik değerlendirme için hazırlanmıştır. Ortak mühendislik soruları iki uygulamanın tasarım kararlarını karşılaştırabilir. Kimlik, özel test verisi, kişisel içerik ve erişim bilgisi içermez.

[PDF biçimini aç](Staj_Defterim_Teknik_Soru_Cevap.pdf)


## 1. Staj Defterim — ürün, SwiftUI ve dosya mimarisi

### 001. Staj Defterim'i bir dakikada tanıtır mısın?

Staj Defterim, öğrencinin farklı stajlarını tarihli günlükler şeklinde kaydeden, fotoğraflara açıklama ekleten, ses kaydı ve desteklenen cihazlarda çevrimdışı Türkçe döküm sağlayan, tek günü veya tüm stajı düzenlenebilir DOCX olarak dışa aktaran bir uygulamadır. iOS 1.0 (3) SwiftUI ve Foundation temelli yerel çekirdekle yazıldı. Hesap, sunucu, reklam veya internet zorunluluğu yoktur. Bu bir üniversitenin resmî şablonunun otomatik ikamesi değildir.

### 002. Neden bu problemi seçtin?

Staj süresince günlük notları, iş fotoğrafları ve öğrenci açıklamalarının dağınık kalması rapor hazırlamayı zorlaştırıyor. Öğrenci her günü kaydedip sonra düzenleyebilmeli ve kısa notları elle Word'e aktarmak zorunda kalmamalı. Proje bu düzenleme ve veri kalıcılığı sorununa odaklanıyor; öğrenci kendi içeriğinden sorumlu kalıyor.

### 003. Swift ve SwiftUI nedir, aynı şey mi?

Swift programlama dilidir; SwiftUI ise Apple platformlarının deklaratif kullanıcı arayüzü framework'üdür. Swift ile veri modelleri, actor, dosya işlemi ve DOCX üretimi yazılır; SwiftUI görünümün hangi duruma göre çizileceğini ifade eder. UIKit, AVFoundation ve Speech gibi Apple framework'leri platform işlevlerini tamamlar.

### 004. Neden SwiftUI kullandın?

İlk hedef iPhone/iPad olduğu için sistem formu, dinamik arayüz, paylaşım, PhotosPicker ve Apple erişim izinleriyle doğal bütünleşme tercih edildi. Geliştirme ve UI testleri Xcode ekosisteminde yürütüldü. React Native/Flutter gibi ortak platform geliştirme de mümkündü; fakat iOS deneyimi ve çevrimdışı yerel işlevler için bu çözümü seçtim. Android ayrı Flutter edisyonudur.

### 005. SwiftUI deklaratif yaklaşımı ne demek?

Ekranın nasıl değiştirileceğini her düğme tıklaması için tek tek komutlamak yerine, veri durumuna göre hangi görünümün oluşacağını tanımlar. State değişince framework ilgili görünümü yeniden değerlendirir. Bu kolaylık, dosya yazımı gibi kalıcı yan etkileri görünüm hesaplamasının dışında yönetme gerekliliğini ortadan kaldırmaz.

### 006. SwiftUI ile UIKit neden birlikte kullanıldı?

SwiftUI ana kayıt, günlük ve dışa aktarım ekranlarını sağlar. Kamera ve sistem paylaşımı gibi doğal iOS akışları UIKit/AVFoundation bileşenleriyle köprülenebilir. UIKit köprüsü platform özelliğini kullanır; tüm uygulamayı UIKit ile yazdığım anlamına gelmez.

### 007. Klasör düzenini açıklar mısın?

Sources/StajDefteriApp içinde StajDefteriApp.swift giriş ve JournalModel, JournalViews.swift liste ekranları, JournalEditors.swift form/düzenleme, PhotoPicker.swift fotoğraf, JournalAudio.swift ses ve ExportView.swift belge dışa aktarımı bulunur. Sources/StajDefteriCore içinde Models.swift, JournalStore.swift, DOCXExporter.swift, DOCXArchive.swift çekirdek sorumlulukları taşır. Tests/StajDefteriCoreTests çekirdek testleri; StajDefteri.xcodeproj iOS hedefi; Package.swift Swift paketinin manifestidir.

### 008. Swift Package Manager ne işe yarıyor?

Package.swift, çekirdek kütüphanenin hedeflerini ve testlerini tanımlar. Foundation tabanlı çekirdeği UI'dan ayırmak, Mac dışında desteklenen Swift ortamlarında iş kurallarının test edilebilmesini sağlar. Xcode uygulama hedefi SwiftUI/UIKit gibi iOS framework'lerini kullanır; Package.swift'nin bulunması native iOS arayüzünü Windows'ta çalıştırmaz.

### 009. Mimarin MVVM mi, Clean Architecture mı?

Mimariyi katman sorumlulukları üzerinden anlatmak daha doğru: SwiftUI View görünümü, JournalModel ekran durumunu ve işlemlerin koordinasyonunu, JournalStore actor veri erişimini, DOCXExporter belge üretimini yönetir. Bu ayrım MVVM yaklaşımına benzeyen yönler taşır ancak her sınıf için tam Clean Architecture veya katı MVVM uyguladığımı iddia etmiyorum. Sınanabilir çekirdek, en önemli tasarım tercihidir.

### 010. SOLID prensiplerinden hangilerini uyguladın?

Özellikle tek sorumluluk: veri modeli, saklama, dışa aktarım ve kullanıcı arayüzü ayrı. UI belgeyi ZIP/XML ayrıntısıyla üretmez ve actor yalnız ekran çizmez. Bu, daha küçük değişiklik ve test aralıkları sağlar. Tüm SOLID maddelerinin eksiksiz sağlandığı, ayrı kapsamlı kod incelemesi olmadan iddia edilmemelidir.

### 011. Staj verisi hangi model ilişkilerinde saklanıyor?

Internship kimlik, öğrenci/okul/staj yeri ve tarih aralığını içerir; JournalEntry bir staj altında tarih ve dört metin alanını taşır. JournalPhoto ve JournalAudioNote, UUID kimliğiyle ilgili medya kaydını temsil eder. Staj → günlük → medya ilişkisi bire-çoktur. Models.swift değer tipleri Codable, Identifiable ve Sendable gibi sözleşmeler taşır.

### 012. UUID ne işe yarar?

Görev, anı, günlük veya fotoğraf gibi nesneleri tutarlı şekilde birbirinden ayırmak için kullanılan benzersiz kimliklerdir. Kullanıcının yazdığı başlık değişse bile UUID aynı kalabilir. Staj'da dosya adı kullanıcı adı yerine UUID ile ilişki kurar; çakışma ve dosya adı güvenilirliği açısından daha sağlam bir yaklaşımdır. UUID bir yetkilendirme anahtarı değildir.

### 013. LocalDate neden Date yerine ayrı bir veri tipi?

Staj kaydı belirli bir takvim gününe bağlıdır, bir UTC anına değil. Date değerini yanlış saat diliminde yorumlamak günün değişmesine yol açabilir. LocalDate yıl/ay/gün anlamını koruyup tarih sırası, tarih aralığı ve aynı gün kontrolünü tutarlı kılar. Bir günlük için eşsiz tarih kuralını uygulamak kolaylaşır.

### 014. Codable nedir? JSONEncoder ve JSONDecoder ne yapar?

Codable, Swift modellerinin belirlenen veri biçimine kodlanıp oradan çözümlenebilmesini sağlayan protokoldür. JournalStore, sürümlü JournalFile içeriğini JSONEncoder ile diske yazar, JSONDecoder ile okur. Bu JSON düz metin bir yapılandırılmış veri biçimidir; kendi başına şifreleme değildir.

### 015. Neden Core Data veya SQLite kullanmadın?

İlk kapsam tek cihaz ve görece az sayıda staj kaydıdır. JSON indeks ve ayrı medya dosyaları daha basit, taşınabilir ve çekirdek testlerinde doğrudan incelenebilir çözüm sunuyor. Eksileri büyük veri setinde tam indeksin yeniden okunması/yazılması, karmaşık sorgu ve migrasyon ihtiyacıdır. Büyük ölçek ve karmaşık arama için SQLite/Core Data daha uygun olabilir.

### 016. Actor nedir, JournalStore neden actor?

Swift actor ortak mutasyona erişimi izole ederek birden fazla eşzamanlı yazma işinin korunan alanı tutarsız değiştirmesini önler. JournalStore okuma/yazma ve medya işlemlerini actor sınırında gerçekleştirir. UI async çağrılarla sonucu alır. Actor, tüm uygulama ve işletim sistemi işlemleri için genel ACID veritabanı garantisi değildir.

### 017. MainActor ve Sendable kavramları ne demek?

MainActor, UI ile ilgili durumun ana aktör üzerinde güvenli koordinasyonu için kullanılır; JournalAudio ve UI modeli buna örnektir. Sendable, bir değerin eşzamanlı yürütme bölgeleri arasında güvenli biçimde aktarılabilmesi için Swift'in tip sistemindeki sözleşmedir. Bunlar kilitsiz sonsuz hız anlamına gelmez; sınırları doğru tanımlayınca veri yarışları azalır.

### 018. Bir günlük kaydı hangi sırayla kalıcı hale geliyor?

JournalStore.saveEntry staj kimliğini, tarih aralığını, aynı gün/kimlik ve medya bağlantılarını kontrol eder. Yeni JPEG ve M4A dosyaları geçerli UUID'lerle yazılır, sonra sürümlü JSON indeks atomik biçimde değiştirilir. Ancak başarılı indeks yazımından sonra referanssız eski medya temizlenir. Kullanıcıya başarı dönmeden önce kayıt tamamlanır.

### 019. Atomik dosya yazımı ne demek? Neden önemli?

Data.write(..., options: .atomic), yeni veriyi geçici dosyaya yazıp eski dosyayı bütün halinde değiştirmeyi amaçlar. Uygulama ortada kapanırsa yarım JSON'un önceki geçerli indeksi ezmesi önlenir. Dosya sistemi ve işletim sistemi kesinti sınırları vardır; birden fazla medya dosyası için tek başına veritabanı transaction'ı değildir.

### 020. Yeni fotoğraf yazıldı ama JSON yazımı başarısız oldu. Ne olur?

commit fonksiyonu yeni yazılan medya URL'lerini listeler. Bir hata olursa yeni medya dosyalarını mümkün olduğunca kaldırır ve writeFailed döndürür. Önceki JSON ve eski referanslı dosyalar korunur; yetim medya temizliği daha sonra load sırasında yeniden denenebilir. Böylece kullanıcı eski kaydı kaybetmeden yeniden deneyebilir.

### 021. Eski fotoğraflar neden JSON yazmadan önce silinmiyor?

Yeni indeks başarısız olursa eski JSON hâlâ eski fotoğraflara başvurur. Fotoğrafı önce silmek veri bütünlüğünü bozar. Doğru sıra yeni medyayı yaz, indeksi başarıyla commit et, artık kullanılmayan medyayı temizle. Bu seçim başarısızlık yolunda eski kayıtların okunabilirliğini korur.

### 022. Bozuk JSON görülürse boş listeyle devam eder misin?

Hayır. JournalStore.readJournal, dosya gerçekten yoksa boş liste döndürebilir; okunamıyor veya çözümlenemiyorsa unreadableJournal hatası verir, sürüm beklenenden farklıysa unsupportedJournalVersion. Bozuk dosyayı boşmuş gibi kaydedip kullanıcının eski verisini ezmek doğru değildir. Sürüm değişikliğinde açık migrasyon politikası gerekir.

### 023. Neden veri indeksinde sürüm alanı var?

Model veya serileştirme biçimi ileride değişebilir. JournalFile sürümü eski biçimi tanımayı ve sessiz veri bozulması yerine kontrollü uyumluluk kararı vermeyi sağlar. Bu sürüm kontrolü tüm gelecekteki migrasyonların zaten yazıldığı anlamına gelmez.

### 024. Staj veya gün silinirse dosyalar ne olur?

İlgili kayıt listeden çıkarılıp yeni indeks kaydedilir; bundan sonra fotoğraf ve ses dizininde artık hiçbir girişin referans vermediği UUID dosyaları kaldırılır. Paylaşılmış bir DOCX daha önce Dosyalar'a veya başka uygulamaya kaydedilmiş olabilir; yerel kaydın silinmesi bu dış kopyaları geri çekmez.

### 025. Kayıtlar telefon değiştirince otomatik gelir mi?

Uygulamanın ürün kapsamı çevrimdışı yerel saklamadır, sunucu hesabı veya otomatik bulut eşitlemesi yoktur. DOCX dışa aktarımı düzenlenebilir belge kopyasıdır, içe aktarılabilir tam veri yedeği değildir. Telefon değişimi ve OS yedekleme davranışı için kesin aktarım garantisi vermem; güvenli yedek/içe aktarım gelecekte tasarlanabilir.


## 2. Staj Defterim — kamera, ses, Word, Android

### 026. Fotoğraf çekme ve albüm seçme arasındaki fark?

Kamera gerçek zamanlı çekim ve kamera izni gerektirir. PhotosPicker albümde kullanıcının seçtiği görsellere sınırlı erişim sağlar. Seçilen görseller günlüğe eklenebilir, her fotoğrafa açıklama eklenir ve yerel JPEG dosyasıyla indeks bağlanır. Kamera izni reddedildiğinde not ve varsa albüm akışı kullanılabilir.

### 027. Fotoğraflar doğrudan JSON içine neden konmadı?

JPEG baytlarını JSON'da base64 ile tutmak indeks boyutunu büyütür, her güncellemede medyanın tekrar yazımını artırır. Ayrı dosyalara UUID referansı hızlı indeks, ihtiyaca göre medya okuma ve temizleme sağlar. Öte yandan referans/dosya tutarlılığını dikkatle yönetmek gerekir.

### 028. Staj Defterim'de ses nasıl kaydediliyor?

JournalAudio.swift AVAudioApplication ile mikrofon iznini sorar, AVAudioSession playAndRecord kategorisini kullanır, AVAudioRecorder ile M4A/AAC tek kanal 24 kHz ve 48 kbps kayıt başlatır. Bu iOS sürümünde kayıt 60 saniyeyle sınırlandırılmıştır. Kayıt geçici dosyada tutulur, kullanıcı kaydettiğinde günlük ve UUID medya ilişkisi kurulur. Bu süre BizBize'nin 5 dakikalık sesli mesajıyla karıştırılmamalıdır.

### 029. Ses kaydı bir dakikada yaklaşık ne kadar yer kaplar?

48.000 bit/s × 60 s / 8 = yaklaşık 360.000 bayt (360 KB, kapsayıcı ek yükü hariç). Örnekleme frekansı 24 kHz, bit hızı 48 kbps ile aynı kavram değildir; biri saniyedeki örnek, diğeri sıkıştırılmış veri akışının bit/s miktarıdır.

### 030. Sesli notu metne nasıl dönüştürüyorsun?

iOS JournalAudio, Speech framework'ünde Türkçe tanıyıcı ve SFSpeechURLRecognitionRequest ile kayıtlı ses dosyasını çözümler. requiresOnDeviceRecognition = true koşulu ve cihazın destek kontrolüyle bulut tabanlı tanımaya geçilmemesi amaçlanır. Döküm düzenlenebilir; izin, dil modeli veya donanım desteği yoksa ses kaydı/dinleme ve manuel metin devam eder.

### 031. Bu konuşmayı yazıya çevirme gerçek yapay zekâ mı?

Konuşma tanıma yerleşik Apple Speech altyapısının cihaz destekli modelinden yararlanır. Ben ayrı bir model eğitmedim, API entegrasyonu yaptım. Günlük taslağı kısa not ve düzenlenmiş dökümü belirli alanlara düzenler, yeni yaşanmış olaylar uydurmaz. Bu üretken bir chatbot değildir.

### 032. Ses kaydı izinleri reddedilirse veya uygulama kapanırsa?

Mikrofon izni yokken kayıt başlamaz ve kullanıcıya açıklama gösterilir. Geçici kayıt dosyası ve aktif audio session doğru kapatılıp gereksiz dosyalar temizlenmelidir; JournalAudio kayıt/dinleme/döküm görevlerini ayrı izler. Günlük metni ve mevcut kayıtlar izin hatası nedeniyle silinmez. Fiziksel cihazda izin ve kesinti kombinasyonları ayrı test ister.

### 033. Günlük taslağı neden otomatik kaydedilmiyor?

Öğrencinin onayı olmadan mevcut günlüğün yerini almamak için taslak düzenlenebilir bir önizleme olarak sunulur. JournalDraft.apply ile kabul edilen bölümler günlüğe işlenir. Bu karar yanlış ses çözümlemesi veya istenmeyen metin değişikliğine karşı kullanıcı kontrolü sağlar.

### 034. Word belgesini nasıl oluşturuyorsun?

DOCX, Open Packaging Convention yapısında ZIP içindeki Office Open XML parçalarından oluşur. DOCXExporter.swift, güncel kayıtları WordprocessingML paragraflarına dönüştürür, styles.xml, ilişkiler, content types ve word/document.xml parçalarını üretir; JPEG'leri word/media altına gömer. DOCXArchive.swift ZIP yapısını yazar. Bu yüzden Word'de metin düzenlenebilir ve belge tek dosya olarak taşınabilir.

### 035. DOCX ile PDF farkı nedir? Neden DOCX seçtin?

DOCX yapılandırılmış metin, stil ve görselleri Word'de düzenlenebilir halde taşır. PDF belge görünümünü sabit tutmaya daha uygundur; teslimde bazen istense de öğrenci rapor üzerinde düzenleme yapabilmelidir. Uygulama DOCX üretir; Word veya uyumlu editörde kullanıcı son düzenlemeyi yapar.

### 036. DOCX içindeki [Content_Types].xml ve .rels ne işe yarar?

Content Types dosyası paket parçalarının MIME/içerik türlerini tanımlar. _rels/.rels paket başlangıcında ana Word belgesinin ilişkisini; word/_rels/document.xml.rels belge içindeki stil ve görsel hedeflerini tanımlayabilir. XML'deki ilişki ID'si ile gömülü JPEG eşleşince Word görseli doğru yerde gösterir. ZIP'in içinde rastgele XML bulunması geçerli DOCX için yeterli değildir.

### 037. XML escaping niye gerekiyor?

Kullanıcı notunda & ve < gibi karakterler olabilir. Bunlar XML'de özel işaretlerdir; doğru escape edilmezse belge parse edilemez veya metin XML yapısını bozabilir. Exporter kullanıcı metnini XML metin alanında güvenli biçimde temsil etmeli, kullanıcı verisini ilişki veya dosya yolu olarak doğrudan kullanmamalıdır.

### 038. DOCX'e gömülen fotoğraflar nasıl doğru günlük altında gösteriliyor?

Exporter günlükleri LocalDate sırasına göre işler; her günün fotoğraf UUID'sini exportSnapshot'tan gelen JPEG Data ile eşler. Fotoğraf için ayrı media parçası ve ilişki oluşturur, açıklamayı ilgili günlükte gösterir. JPEG eksik veya geçersizse işlem hata verebilir; yanlış güne fotoğraf sessizce kaydırılmaz.

### 039. Tek günlük Word hatasını nasıl çözdün?

Önceden tüm stajın belgesini üretmek temel yoldu. Build 3'te exportSnapshot(internshipID, entryID) actor içinde yalnız seçilen kaydedilmiş günün girişini ve fotoğraflarını döndürür. DOCXLayout.singleDay tek giriş koşulunu doğrular; toplu düzen ise kapak ve her günlük için sayfa başlangıcını korur. Başka günün metin veya fotoğrafının dosyaya girmemesi test edildi.

### 040. exportSnapshot neden önemli? Direkt UI verisini veremez miydin?

Taslak veya ekranda görünen veri ile son kaydedilmiş veri farklı olabilir. Actor içindeki snapshot belirli staj ve girişle ilgili kayıt/medyayı aynı işlemin tutarlı görünümünden toplar. Exporter ayrı belge üretir. UI'dan bağımsız çekirdek testleri bu sözleşmeyi doğrulayabilir.

### 041. Word üretiminde yarım dosya oluşmasını nasıl engelliyorsun?

Exporter önce yeni bir geçici .docx.tmp dosyası yaratır; arşiv parçalarını yazar ve kapatır. İşlem tamamlanırsa dosya hedef URL'ye taşınır; hata halinde geçici dosya temizlenir. Read/write yarıda kalırsa var olan belgeyi yanlışlıkla başarıyla oluşturulmuş gibi sunmaz. UUID tabanlı geçici dosya adı yarış riskini azaltır.

### 042. ZIP, CRC32 ve XML birlikte ne işe yarıyor?

DOCX arşivi parçaları ZIP girişlerinde paketler. CRC32, ZIP girdilerindeki tesadüfi bozulmanın saptanmasına yardımcı olan kontrol değeridir; kriptografik imza değildir. XML paragraflar, biçim ve ilişkileri ifade eder. Bu üç yapı Word'ün belgeyi açması için birlikte çalışır.

### 043. Word belgesine ses dosyaları da ekleniyor mu?

Hayır, mevcut kapsam metin, gömülü fotoğraf ve açıklamalardır. Kullanıcının düzenlenmiş metne uyguladığı ses dökümü günlüğün metniyle girebilir, ham M4A dosyası ZIP'e eklenmez. Bu, belge boyutu ve Word uyumluluğu açısından bilinçli sınırdır.

### 044. Uygulamanın veri güvenliği nasıl sağlanıyor?

Veri uygulamanın yerel sandbox alanında saklanır, uygulama sunucusu veya kayıt hesabı yoktur. Kamera, fotoğraf ve mikrofon erişimi işletim sistemi iznine bağlıdır. Ses dökümü cihaz üzerinde çalışır; dosya paylaşımı kullanıcı seçimiyle gerçekleşir. Yerel sandbox kendi başına özel uygulama düzeyi E2EE veya her türlü yedekten korunma garantisi değildir.

### 045. Staj Defterim'i uçak modunda çalıştırabilir miyiz?

Evet, temel staj/günlük, yerel fotoğraf/ses, metin ve DOCX işlemleri internet gerektirmez. Türkçe cihaz üstü konuşma tanıma için gerekli model ve donanım önceden mevcut olmalıdır; şart sağlanmazsa manuel düzenleme kullanılabilir. Bir paylaşım sağlayıcısı internet isteyebilir, ancak belge üretimi yereldir.

### 046. Flutter nedir, Dart nedir? Android sürümü hangi dizinde?

Dart dil, Flutter ise UI framework'üdür. Android sürümü main/android-flutter altında ayrı bir proje olup pubspec.yaml bağımlılık manifestidir. lib/main.dart ekranlar, journal.dart veri modelleri ve yerel depolama, voice.dart ses, daily_draft.dart taslak, docx.dart ve docx_templates.dart Word üretimi, recovery.dart kurtarma yardımcılarıdır. iOS SwiftUI kodunu Windows'ta Flutter ile derlemiyoruz.

### 047. Flutter'ın durum yönetimi SwiftUI'daki actor ile aynı mı?

Android journal.dart içindeki Journal ChangeNotifier ve seri bir Future kuyruğu kullanır. notifyListeners ile Flutter UI güncellenebilir; _serialized yardımcı işlemleri sıralar. SwiftUI iOS tarafındaysa JournalStore actor kullanılır. Amaç tutarlı yerel kayıt ve arayüz güncellemesidir; dil/mekanizma farklıdır.

### 048. Android'de konuşmayı yazıya çevirme iOS'takiyle aynı mı?

Main dalındaki temel Android edisyonunda desteklenen Android 12+ cihazın Türkçe çevrimdışı modelini kullanan canlı dikte ve ses kaydı vardır; kaydedilmiş sesi sonradan çözümleme bu edisyonla aynı özellik değildir. Ayrı android/play-store-review adayı kayıtlı ses çözümlemeyi ekler. Android'in Google Play'de yayımlandığı doğrulanmadı. Platform, sürüm ve cihaz desteğini ayrı anlatırım.

### 049. Emülatör ile gerçek cihaz arasında ne fark var?

Android emülatörü sanal Android cihazı çalıştırarak uygulamanın ekranlarını ve temel akışını gösterebilir. Bu bilgisayarın Windows olması emülatörün Android hedefi olmasını değiştirmez. Kamera, mikrofon, cihaz dili, üreticiye özgü dosya seçici ve gerçek performans fiziksel cihazda farklı olabilir. Flutter bağımlılıklarının kurulması emülatörün ADB bağlantısı olduğunu kanıtlamaz.


## 3. Test, teknik karar ve Apple yayın süreci

### 050. Test türlerini ayırarak anlatır mısın?

Unit test tek helper/model davranışını sınar; integration test birden fazla katmanın birlikte çalışmasını doğrular; UI testi gerçek ekrana dokunma, yazma ve gezinme yapar. Simulator/Android emulator fiziksel cihaz değildir. Kullanıcı kabul testi gerçek telefon, izin ve ağ koşullarını içerir; mağaza onayı ise Apple'ın inceleme kararıdır.

### 051. Staj Defterim'de hangi testler var?

Çekirdek Swift paketinde kayıt açma, düzenleme, silme, başarısız yazımdan geri dönüş, LocalDate ve DOCX biçimi/güncel veri kapsamı gibi 7/7 temel doğrulama kayıtlıdır. Build 3'te ayrı tek günlük DOCX ve klavye kabul kontrolleri geçti. İlk Build 1 gerçek iPhone 16 videosu kamera, ses, taslak ve Word akışı gösterdi; Build 3'ün yeni davranışını o video kanıtlamaz.

### 052. Negatif test nedir? İki örnek ver.

Olumlu senaryo başarılı işlemi, negatif test geçersiz veya izinsiz işlem karşısında doğru reddi sınar. BizBize'de üçüncü hesabın başka çiftin mesajını okuması reddedilmeli; aynı davete ikinci katılımcıdan sonra katılma engellenmeli. Staj Defterim'de aynı güne ikinci günlük, geçersiz fotoğraf ve bozuk indeks kontrollü hata vermeli; eski geçerli kayıt korunmalı.

### 053. Regresyon testi ne demek?

Bir hata düzeltilirken önceki doğru davranışın bozulmadığını kontrol eder. Örneğin Build 3 klavye düzeltmesi yaparken kayıt ekranındaki yazı alanlarının odağı ve kaydırmadan sonra kapanması; tek gün Word seçerken toplu Word kapağı ve gün sırasının korunması gerekir. BizBize medya değişikliğinde metin gönderimi ve üyelik/izin kuralları yeniden denetlenir.

### 054. GitHub Actions nedir ve neden kullandın?

GitHub'ın CI otomasyonudur. Commit/PR veya manuel çalıştırmada belirli işletim sistemi ve araç zincirinde kod derlenebilir, testler yürütülebilir ve artefakt üretilebilir. Windows bilgisayarda Xcode bulunmadığı için macOS runner ile native arşiv ve simülatör doğrulaması yaptık. Runner kapasitesi, başarısızlık veya iptal uygulama kodu hatasıyla aynı değildir.

### 055. CI ve CD arasındaki fark?

CI kod değişikliklerini sık derleyip otomatik testlerle birleştirme yaklaşımıdır. Continuous Delivery, doğrulanmış paketi yayınlanabilir hale getirme; Continuous Deployment ise onaylı kurallarla üretime otomatik dağıtma anlamına gelebilir. Bizde test/derleme ile Apple'a gerçek gönderim ve otomatik/manuel yayın ayarları ayrıdır; tüm CI sonucu mağazada yayınlanmaz.

### 056. Git commit, branch, PR ve tag nedir?

Commit kaynak dosyaların belirli bir anlık görüntüsünü tanımlayan SHA içerir. Branch hareket eden bir commit göstergesidir; PR iki dal arasındaki değişikliklerin incelenmesi/birleştirilmesi teklifidir. Tag belirli bir revizyonu sabitlemek için kullanılabilir. App Store sürümü/Build numarası ile commit aynı formatta değildir, yayın belgesinde eşleştirmek gerekir.

### 057. Git clone sırasında RPC failed veya early EOF görülürse ne yapılır?

HTTP aktarımı tamamlanmadan kesildiğinde Git paketi eksik kalabilir. Yeni ve ayrı bir klasöre HTTP/1.1 ile depth=1 ve single-branch kullanılarak güncel çalışma ağacı daha küçük bir aktarım olarak alınabilir. Bu uygulamanın derleme hatası değildir; eksik depoda paket yöneticisi çalıştırılmamalıdır.

### 058. Node.js, npm, package.json ve package-lock.json nedir?

Node.js JavaScript çalışma zamanıdır; npm paket yöneticisidir. package.json bağımlılık aralıklarını ve çalışma komutlarını tanımlar, package-lock.json çözülmüş kesin bağımlılık ağını sabitler. npm ci mevcut lock ile temiz ve tekrar üretilebilir kurulum yapar. Proje kökü dışından çalışırsa package.json/lock bulunamaz. Flutter tarafında benzer proje manifesti pubspec.yaml'dır.

### 059. IPA, APK, Xcode archive ve PKG arasındaki fark?

IPA, imzalanabilen iOS uygulama paketi; APK Android uygulama paketi; .xcarchive Xcode derleme/arşiv çıktısı; Mac App Store için PKG imzalı yükleme paketi olabilir. Arşivin başarılı üretilmesi tek başına geçerli cihaz imzası veya Apple inceleme onayı değildir. Her platformun uygun paketini kullanmak gerekir.

### 060. Bundle identifier neden önemli?

Apple uygulamanın kimliğini bundle identifier üzerinden ilişkilendirir. Sürüm güncellemesi, sertifika/provisioning profile yetkileri ve App Store Connect kaydı doğru uygulama kimliğiyle uyumlu olmalıdır. Android package name benzer kimlik işlevini görür. Adı görünümde değiştirmek kimliği değiştirmeyi gerektirmez.

### 061. Sürüm numarası ile build numarası farkı ne?

Version kullanıcıya görünen sürüm etiketidir; build her teslim edilen ikili paketin ayırt edilmesinde kullanılır. Staj Defterim 1.0 (3), BizBize mobil 0.1.3 (12), ayrı Mac 0.1.3 (14). Aynı sürüm altında bir düzeltme yeni build ile sunulabilir; Build 2 gibi bir aday mağazaya hiç gönderilmemiş olabilir.

### 062. Code signing nedir? Neden imza gerekiyor?

İmza uygulamanın yetkili geliştirici tarafından üretildiğini ve imza kapsamındaki içeriğin değiştirilmediğini doğrulamaya yardımcı olur. Sertifika kimlik ve açık anahtar bilgisi, özel anahtar imza üretimini sağlar; provisioning profile uygulama, ekip, yetkiler ve dağıtım türü ilişkisini sınırlar. İmza, uygulamanın her davranışının güvenli veya hatasız olduğunu kanıtlamaz.

### 063. Ad Hoc paket ile App Store dağıtımı farkı?

Ad Hoc cihaz listesinde kayıtlı iPhone'lara imzalı test kurulumu sağlar; liste dışında yükleme kabul edilmeyebilir. App Store dağıtımı Apple'ın inceleme ve dağıtım hattına uygun ayrı sertifika/profil/paket ister. BizBize Build 12 iki iPhone'da denendi, aynı kod mağaza için dağıtım imzasıyla hazırlandı. Test IPA'sı doğrudan App Store ürünü değildir.

### 064. Mac bilgisayarın olmadan iOS derlemesini nasıl yaptın?

Kaynak kod GitHub'da, geliştirici çalışması Windows'ta sürdürüldü. macOS çalıştırıcısı olan CI üzerinde Xcode arşiv ve simülatör testleri yapıldı. Ardından yetkili imzalama profili ve dağıtım adımlarıyla paket elde edildi. Fiziksel telefon kurulumu Windows USB araçlarıyla ayrı test edildi; Windows üzerinde Xcode/SpriteKit simülatörü çalıştırmış değilim.

### 065. App Store Connect ve App Review farkı nedir?

Connect mağaza kaydını, metadata, görseller, sürüm, derleme ve başvuruyu yönettiğimiz portaldır. App Review Apple'ın yüklenen paketi teknik ve içerik kuralları bakımından incelemesidir. Paketin işlenmesi, seçilmesi, inceleme kuyruğuna gönderilmesi, onay ve public listede görünmesi ayrı durumlardır.

### 066. Apple Staj Defterim'e neden 2.1 uyarısı verdi?

7 Aralık'taki ilk incelemede 2.1 Information Needed kapsamında gerçek iPhone ekran kaydı ve ek açıklama istendi. Gerçek cihaz videosu ve yedi maddelik açıklama ile aynı Build 1 tekrar incelemeye verildi. Bu, tüm işlevlerin çalışmadığına dair kesin bir kod teşhisi değildi. Sonra klavye ve tek günlük DOCX için yeni Build 3 hazırlandı, eski başvuru çekildi ve 10 Aralık'ta Build 3 onaylandı.

### 067. Staj Defterim Build 2'nin başına ne geldi?

Tek günlük Word kapsamı doğrulandı fakat kısa staj formundaki klavye hareketi kabul testini geçmedi. Build 2 incelemeye gönderilmedi. Build 3 doğal kaydırmalı klavye davranışını ve tek günlük DOCX'i düzeltti; gönderilen ve onaylanan sürüm 1.0 (3) oldu.

### 068. ITMS-90725 uyarısı neydi?

İlk Staj yükleme günlüğünde SDK koşuluyla ilgili ITMS-90725 uyarısının teslimi engellemediği yer alıyor. Uyarı, inceleme sonucu ve kabul durumu ayrı olgulardır. Gelecek yüklemede o tarihteki güncel Xcode/iOS SDK gerekliliği Apple'ın resmî kaynağından doğrulanmalı; bu kodu gördüm diye her eski SDK'nın kullanılabilir olduğunu söylemem.

### 069. Mağaza görsellerini ve gizlilik beyanını nasıl hazırladın?

Gerçek simülatör ekranları ve kişisel olmayan örnek verilerle iPhone/iPad ve Mac ayrı ölçülerde oluşturuldu. BizBize için sekiz dilde metadata ve destek bilgileri, Staj Defterim için Türkçe ilk mağaza kapsamı belgelendi. Veri işleme beyanı gerçek özelliklerle eşleşmeli, örneğin uçtan uca şifreleme veya canlı doğrulanmamış işlevler varmış gibi sunulmamalıdır.

### 070. App Store'a gönderince hemen yayınlanıyor mu?

Hayır, Apple paketi işler ve inceleme kararı verir; onay sonrası otomatik veya manuel yayın ayarı farklıdır. Staj Defterim 10 Aralık'ta 1.0 (3) Ready for Distribution ile Türkiye mağazasında doğrulandı. BizBize iOS 0.1.3 (12) 21 Aralık'ta canlı; Mac Build 14 otomatik yayın seçili fakat karar doğrulanmadı. Bölge seçimi tek başına o bölgeden indirme kanıtı değildir.

### 071. KVKK/GDPR uyumunu nasıl savunursun?

Veri minimizasyonu, rıza temelli konum, yetki kontrolü, hesap silme, gizlilik bilgisi ve gereksiz üçüncü taraf SDK kullanmama gibi teknik tedbirleri anlatırım. Teknik tedbirler tek başına tam hukuki uyumun ispatı değildir. BizBize bulut hizmetleri ve sınır ötesi işleme; Staj yerel veri ve kullanıcı tarafından DOCX paylaşımı açısından farklı risk taşır. Hukuki değerlendirme ayrıca yürütülmelidir.

### 072. Testte gerçek kullanıcı verileri neden kullanılmıyor?

Kişisel sohbet, konum, fotoğraf ve öğrenci bilgileri test çıktısı veya public repo aracılığıyla açığa çıkabilir. Sentetik hesaplar, örnek günler ve kurgusal görseller eşdeğer iş akışını kişisel bilgi açmadan gösterebilir. Test parolaları, cihaz belirteçleri, imza sertifikasının özel anahtarı, özel IP ve canlı erişim bilgileri sunumlarda yer almamalıdır.

### 073. Ürünlerinizde en büyük teknik fark?

Staj Defterim yerel-first, tek cihazlı, hesap gerektirmeyen dosya/Word üretimi üzerine kurulu. BizBize iki kullanıcının paylaşılan ve ağ üzerinden eşitlenen verisi için kimlik, yetki, eşzamanlılık, bildirim ve dağıtık durum yönetimine ihtiyaç duyar. Yerel saklama yeterli olmadığında uzak servis kullanılır; her ürüne aynı mimariyi dayatmadım.

### 074. Hangi tasarım kararını değiştirmek isterdin?

BizBize'de gerçek teslim makbuzunun yeniden denenmesi, ön planda bildirim bastırma/temizleme ve medya ölçeklenmesi; Staj'da güvenli dışa aktarılabilir yedek, daha kapsamlı cihaz kabulü ve büyük indeksler için ölçüm düşünülebilir. Değişiklikleri test ve kullanıcı geri bildirimiyle doğrular, mevcut çalışan sürümü sessizce bozmazdım.

### 075. Kullanıcı sayıları, hız veya güvenlik başarısı hakkında hangi sayıları söylemelisin?

Yalnızca doğrulanmış sayıları. 333 çıkartma, 120 mesaj sorgu sınırı, 200 anı limiti, ses kaydı süre/boyutları gibi kaynakla doğrulanan ürün değerleri; tarihli test sonuçları ayrı. App Store indirme/rating sayısı ayrıca gerçek Analytics/Sales and Trends verisi gerektirir. Testin geçmesi hız rekoru, popülerlik veya güvenlik sertifikası anlamına gelmez.


## 4. Teknik savunma ve canlı gösterim

### 076. Geliştirme dalı, önizleme ve mağaza sürümü nasıl ayrılır?

BizBize main dalı PostgreSQL vaka çalışmasıdır; telefondaki iOS uygulamasının kesin kaynağı c155572. Bugün indirilen ios/firebase-spark-notes branch head'i ayrıca değişmiş olabilir; web örnek dünyası yalnız önizlemedir. Staj Defterim Android Flutter gösterimi ayrı edisyon; Apple ürününün asıl kaynağı b28de7c'dir. Hangi ortamı gösterdiğimi söyler, mağazadaki gerçek uygulamayı iPhone'dan açarım.

### 077. Staj Defterim demosunu nasıl sıraya koyarsın?

Android emülatöründe sentetik bir staj aç, tarihli günlük oluştur, dört alanı doldur, kaydet ve geri aç. Mümkünse örnek fotoğraf ekle, Word çıktısını göster. Asıl yayımlanan iOS sürümünü iPhone'da ayrıca aç. VS Code'da Models.swift, JournalStore.swift, DOCXExporter.swift ve JournalAudio.swift üzerinden veri ile çıktı akışını anlat.

### 078. Staj Defterim'i Windows'ta nasıl çalıştırırsın?

VS Code'da proje altındaki android-flutter klasörüne geç; flutter pub get bir kez. Emulator ID Medium_Phone_API_36.0; Android SDK emulator.exe ile -avd Medium_Phone_API_36.0 -no-snapshot-load başlat. Telefon ana ekranı açıldıktan sonra flutter devices ve flutter run. Windows/Chrome hedefleri bu projede desteklenmez; iOS için Mac/Xcode veya fiziksel iPhone gerekir.

### 079. Npm ci veya flutter run proje kökü bulunamadı derse?

İlk olarak terminalin gerçekten package.json veya pubspec.yaml içeren klasörde olduğunu doğrularım (PowerShell Get-Location, Get-ChildItem). VS Code'da üst klasör açmak terminalin otomatik alt proje dizininde olduğunu garanti etmez. Eksik dosya hatası framework veya uygulama kaynak kodunun bozuk olduğunu göstermez. Doğru klasöre cd yaptıktan sonra komutu çalıştırırım.

### 080. Flutter emülatörü listede var ama flutter run cihaz bulamıyor, neden?

flutter emulators kurulu sanal aygıtları, flutter devices ise bağlı ve kullanılabilir cihazları listeler. SDK platform-tools/adb.exe devices -l boşsa emülatör ADB'ye henüz bağlanmamış olabilir. Android emülatörünü ayrı işlemde başlatıp tamamen açılmasını bekledik; gerektiğinde ADB sunucusunu yeniden başlattık. flutter create . mevcut projeyi değiştireceği için çözüm olarak kullanılmamalı.

### 081. İşlem akışını bir kaynak fonksiyonu üzerinden açıklayabilir misiniz?

BizBize için joinPair: kodu normalize et, transaction'da profil ve davet durumunu oku, kendine/aktif çifte/süresi dolmuş koda izin verme, pending daveti iki üyeli active yap ve profili aynı transaction'da bağla. Staj için JournalStore.commit: yeni medyayı yaz, JSON indeksini atomik kaydet, hata halinde yeni medyayı temizle, başarıdan sonra yetimleri sil. İkisinde de hata yolunu ve korunan veri değişmezini anlatmak önemlidir.

### 082. Bir saldırgan uygulamanın arayüzünü değiştirirse ne yaparsın?

Arayüz kısıtının güvenlik olmadığı varsayımıyla sunucu/kural tarafında kimlik, üyelik ve şema doğrulamasını yürütürüm. Testte geçerli hesapla izinsiz talep yapar ve sunucu reddini kontrol ederim. Staj'da satıcının backend verisi yok; yerel sandbox ve OS izinleri önemli. Root/jailbreak gibi cihaz güvenliğinin kırıldığı durumlara kesin koruma iddia etmem.

### 083. Veri kaybı ve performans arasında nasıl karar verdin?

Staj'da önce yeni medya, sonra atomik indeks ve ancak başarıdan sonra temizleme veri bütünlüğünü öncelikli kılar. BizBize'de tutarlı transaction, sınırlı sorgu ve izin denetimi doğruluğu korur, ancak ağ maliyeti vardır. Bir tek hız ölçüsü bütün kaliteyi temsil etmez; hata, gecikme, görünürlük ve maliyeti beraber değerlendiririm.

### 084. Hataları nasıl bulup çözdüğünü iki örnekle anlat?

Staj Build 2 klavye kabulünde sorun çıkınca Build 3'te doğal kaydırmalı klavye davranışı ve seçili günlük exportSnapshot ayrı doğrulandı. BizBize Mac Build 13 Apple'ın kategori ve kurulum izin hatasına takılınca Build 14'te Info.plist kategori ve kurulu dosya modları doğrulandı. Her iki örnekte de sadece değişiklik değil, kabul koşulu ve yeni test kanıtı önemlidir.

### 085. Bütün özelliklerin çalıştığını iddia etmek doğru mu?

İncelenen mağaza sürümlerinin doğrulanmış kapsamını söylerim. BizBize normal fotoğraf, 5 dk ses, mesaj, sticker, görev ve Anılar gibi akışlarla yayınlandı; tek görünümlük fotoğraf yok, teslim/notification iyileştirmeleri açık iş. Staj temel kayıt, fotoğraf, ses ve DOCX akışları doğrulandı; cihaz üstü Türkçe döküm cihaz desteğine bağlı. Tüm cihazlarda her izin kombinasyonunun test edildiği iddiasında bulunmam.

### 086. Ders ve teknik gösterimlerde neden sentetik test verileri kullanılır?

Ürün gerçek kişisel veri sakladığı için ders gösteriminde örnek dünyayı ve sentetik kayıtları kullanmak daha güvenlidir. Gerçek iPhone göstergesinde de kişisel sohbet ve staj içeriği yerine kurgusal örnek açarım. Bu, uygulamanın ana işleyişini göstermek için yeterlidir; kimlik bilgisi veya özel kullanıcı verisi paylaşmak teknik kanıtın gerekli parçası değildir.

### 087. Yapay zekâ desteği ile geliştirme ve ürün özellikleri nasıl ayrılır?

Teknik belgelerde yapay zekâ destekli geliştirme ile ürünün kendi işlevleri birbirinden ayrılır. Geliştirici problem, kapsam, tasarım kararları, kaynak kod ve doğrulanmış test sonuçlarını açıklayabilmelidir. Staj Defterim'in Speech tanıması yerleşik cihaz modelini kullanır; BizBize ise üretken yapay zekâ sohbet robotu değildir.

### 088. Canlı gösterimde internet bağlantısı kesilirse ne yapılır?

Önceden npm/flutter bağımlılıklarını kur, emülatörü başlatıp dene, PDF'leri ve repo kodlarını çevrimdışı erişilebilir tut. BizBize'nin web örnek dünyası gerçek hesabın online eşitlenmesine ihtiyaç duymadan sunum amaçlı kullanılabilir; gerçek canlı ağ akışını garanti etmez. Staj Defterim yerel not ve Word üretimini çevrimdışı gösterebilir. Canlı hizmet kesilirse bunu açıkça belirt, sahte başarılı test gösterme.


## Kaynaklar

- [iOS kaynak b28de7c](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/b28de7c1851e17b5540a91008943b52f0b310671)
- [Ders raporu, sunum ve yayın günlüğü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/main/docs/ders)
- [Android edisyonu](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/main/android-flutter)
- [Geliştirme dalları](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/GELISTIRME-DALLARI.md)
