# Staj Defterim
## Çevrimdışı staj günlüğü ve düzenlenebilir Word çıktısı

**Mobil Uygulama Geliştirme · Proje Raporu**  
**Hazırlayan:** Burak Şanlı  
**Durum kesiti:** 10 Aralık 2026 · iOS/iPadOS 1.0 (3)

### Öz

Staj öğrencileri gün içinde kısa notlar ve fotoğraflar toplar; teslim sırasında bu malzemeyi tekrar düzenlemesi, doğru günlerle eşleştirmesi ve düzenlenebilir bir belge hazırlaması gerekir. Staj Defterim, bu iki işi aynı akışta birleştiren çevrimdışı bir mobil uygulamadır. Öğrenci stajını tanımlar, tarihli kayıt oluşturur, metin ve açıklamalı fotoğraf ekler, isterse ses kaydeder ve desteklenen cihazlarda Türkçe döküm alır. Kullanıcı taslağı denetler ve kaydedilmiş tek bir günü veya tüm stajı düzenlenebilir Word belgesine aktarır.

iOS istemcisi SwiftUI ile, temel veri ve belge işlevleri Foundation tabanlı Swift paketiyle geliştirildi. Kayıt ve belge davranışı otomatik testlerle, temel mobil akışlar simülatörle, bir örnek belge Microsoft Word ile değerlendirildi. Apple’ın 2.1 ek bilgi talebi sonrasında aynı sürümün temel akışı fiziksel iPhone’da gösterildi. Kamera, mikrofon ve cihaz içi tanıma tek akışta gözlendi; doğruluk ve erişilebilirlik kapsamlı biçimde ölçülmedi. 1.0 (1), fiziksel kayıt ve yazılı yanıtla 7 Aralık 2026’da yeniden gönderildi. Sonrasında tek günlük Word dışa aktarımı ve doğal iOS klavye hareketi eklendi. Düzeltilen 1.0 (3), 10 Aralık’ta öncekinin yerine incelemeye gönderildi. Apple 10 Aralık’ta Derleme 3’ü onayladı. Panelde **Ready for Distribution**, [Türkiye App Store’da](https://apps.apple.com/tr/app/staj-defterim/id6843823793) ürünün halka açık sayfası doğrulandı.

**Anahtar sözcükler:** SwiftUI, çevrimdışı saklama, konuşma dökümü, DOCX, App Store Connect.

### Okuma haritası

1. Problem ve proje hedefi · 2. Gereksinimler ve örnek akış · 3. Mimari ve veri modeli · 4. Ses, fotoğraf, taslak ve mahremiyet · 5. Word üretimi · 6. Doğrulama · 7. App Store hazırlığı ve imzalama · 8. İnceleme başvurusu ve durum · 9. Sonuç ve kaynaklar. Süreç incelemesi: 10. İlk fikirden başvuruya · 11. Apple 2.1 · 12. Fiziksel iPhone kurulumu · 13. Kayıt ve yeniden gönderim · 14. Yeni özellikler, Derleme 3 ve bölge ayarları · 15. Kaynaktan mimari inceleme · 16. DOCX hattı ve sürüm kanıtı.

## 1. Problem ve proje hedefi

### 1.1 Problem

Staj kaydı yalnızca yapılan işleri sıralamaz. İşin yöntemi, sonucu ve öğrencinin ne öğrendiği de zaman içinde korunmalıdır. Bağlamı unutulan fotoğraflar ve farklı günlerin notlarının karışması, teslimden önce yeniden çalışma doğurur. Bu nedenle amaç genel bir not uygulaması geliştirmek değil; kısa ve farklı biçimlerdeki girdiyi tarihli, tutarlı ve düzenlenebilir bir rapora dönüştürmektir.

### 1.2 Araştırma sorusu

**Hesap ve İnternet gerektirmeden, telefonda yakalanan kısa staj notları ve görseller nasıl düzenlenebilir bir Word belgesine dönüştürülebilir?** İlk başarı ölçütü, girişlerin bir stajla ve takvim günüyle ilişkisinin kaydedildikten sonra da korunmasıdır. İkincisi, aynı içeriğin doğru günlük altında hiç yeniden yazılmadan Word’de düzenlenebilmesidir. Zaman tasarrufu ve kullanıcı memnuniyeti ölçülmedi, bunlar tasarım hedefidir.

### 1.3 Fikirden sürüme

Önce staj, günlük, fotoğraf ve belge akışının çekirdeği oluşturuldu. Sonra yerel ses kaydı, koşullu Türkçe döküm ve düzenlenebilir taslak ayrı geliştirme odağı oldu. Uygulama sınamalarıyla birlikte destek belgeleri ve mağaza görselleri hazırlandı. Derleme ve imza doğrulandıktan sonra paket Apple'a aktarıldı, App Store sürümüne seçildi ve incelemeye gönderildi. Flutter tabanlı Android deneme sürümü ayrı tutuldu.

### 1.4 Kapsamın sınırı

Uygulama bir okulun teslim sisteminin yerini tutmaz ve okulun şablonuna otomatik uygunluk iddiasında bulunmaz. Girdi sahipliği öğrencidedir. Döküm veya taslak, gerçekleşen işi bağımsız doğrulamaz. Bulut hesabı ve cihazlar arası senkronizasyon bir özellik olarak sunulmaz. Raporun odak noktası iOS başvurusudur; Android bu başvurunun kapsamında değildir.

## 2. Gereksinimler ve örnek akış

### 2.1 İşlevsel gereksinimler

- **G1 · Staj:** Öğrenci, okul, bölüm, öğrenci numarası, iş yeri ve tarih aralığı ile staj oluşturma; yeniden açma, düzenleme ve silme.
- **G2 · Günlük:** Takvim günü seçme; “Ne yaptım”, “Nasıl yaptım”, “Sonuç” ve “Öğrendiklerim” alanlarını kaydetme.
- **G3 · Fotoğraf:** Sistem seçicisinden veya izin verilmiş kameradan görsel alma, açıklama ekleme ve doğru günle ilişkilendirme.
- **G4 · Ses ve taslak:** Yerel kayıt; izin ve cihaz desteği olduğunda Türkçe döküm. Öğrenci taslağı denetleyebilir, düzeltebilir veya uygulamayabilir.
- **G5 · Belge:** Seçilen tek günün ya da tüm stajın metni ve açıklamalı fotoğraflarından düzenlenebilir DOCX üretimi. Kapaklı toplu belge korunur. Ham ses belgeye gömülmez.

### 2.2 Nitelik gereksinimleri

**Güvenilirlik:** Yazma hatasında önceki geçerli kaydın korunması. **Mahremiyet:** Günlük içeriğinin geliştirici sunucusuna gönderilmemesi. **Uyumluluk:** iOS/iPadOS 17 ve üzerinin hedeflenmesi. **Kullanılabilirlik:** İzin reddedilirse yazılı akışın açık kalması. **İzlenebilirlik:** Kaynak kodu, test ve dağıtım kanıtlarının birbirinden ayırt edilebilmesi.

### 2.3 Sentetik kullanım senaryosu

Öğrenci “Örnek Atölye Stajı” açar ve bir takvim günü seçer. “Test verisiyle liste ekranını kontrol ettim” ifadesini iş bölümüne, izlediği adımları yöntem bölümüne, gerçek gözlemini sonuç bölümüne yazar. Fotoğrafa hangi testi gösterdiğini açıklayan bir başlık ekler. Dilerse ses kaydını döktürür; terimleri denetler ve düzenlenebilir taslağı uygular. Son olarak **Word’e aktar** bölümünde tek günü veya tüm stajı seçer ve belgeyi sistem paylaşım arayüzünden istediği hedefe kaydeder.

### 2.4 İstisnalar

Kamera veya mikrofon izni verilmezse ilgili işlev kullanılamaz; metinle kayıt tutulabilir. Konuşma tanıma bulunmadığında çevrimiçi tanıyıcıya geçilmez. Kayıp veya bozuk fotoğraf, belge üretiminde hata yoludur. Uygulama içinden silme, daha önce başka bir uygulama veya konuma kaydedilmiş kopyayı silmez.

## 3. Mimari ve veri modeli

### 3.1 Katmanlar

- **Sunum:** SwiftUI stajları, günlükleri, düzenlemeyi ve paylaşımı yönetir. UIKit ve AVFoundation kamera akışında, PhotosPicker kullanıcı tarafından seçilen görsellerde kullanılır.
- **Alan ve depolama:** StajDefteriCore, veri modelleri ile JournalStore ve tarih davranışını içerir. Arayüzden ayrı olduğu için çekirdek işlemler başsız test edilebilir.
- **Belge:** DOCXExporter, güncel bir staj ve eklerinden Word paketini üretir. Arayüz ZIP ilişkilerini veya Word XML biçimlerini bilmek zorunda kalmaz.
- **Dağıtım:** Xcode projesi, GitHub Actions ve Apple paneli. Dağıtım yetkisi yerel uygulama verisinden ve kaynak depodan ayrıdır.

### 3.2 Veri ilişkileri ve tarihler

Bir Internship birden çok JournalEntry içerir. Günlük kimliği, LocalDate değeri ve dört metin bölümüyle tanımlanır. JournalPhoto kendi kimliğini ve açıklamasını taşır; ses eki isteğe bağlıdır. Sürüm adayında eski kayıtta ses alanı yoksa boş ses listesi döndürülür. LocalDate, tarihleri salt bir saat damgası olarak tutmak yerine Gregoryen gün bileşenleriyle modeller. Bu yüzden saat dilimi değiştiğinde önceki günlük başka bir güne kaymaz. Belge tarihi bu gün değerlerinden sıralar [1–3].

### 3.3 Yerel kayıt bütünlüğü

Swift actor olarak tanımlanan JournalStore, okuma ve yazmayı sıraya alır. Ana kayıt sürümlü JSON, fiziksel görseller ise ayrı JPEG dosyalarıdır. Yeni fotoğraflar önce yazılır; ana kayıt atomik olarak değiştirilir. İşlem tamamlandıktan sonra artık kullanılmayan dosyalar temizlenir. Bu sıra, başarısız yazmada önceki geçerli kaydın korunmasına yöneliktir. Kaydı yeniden açma ve başarısız yazmadan sonra yeniden deneme testlerde ayrı senaryolardır. Bu teknik, cihaz arızasına karşı bir bulut yedeği vaadi değildir.

## 4. Ses, fotoğraf, taslak ve mahremiyet

### 4.1 Görsel bağlam

Fotoğraf ilgili günlükle ilişkilendirilir ve açıklaması kullanıcı tarafından değiştirilebilir. İzinler işletim sistemi seçicileri ve uygulama akışına bağlıdır. Açıklama “görüntü 1” gibi soyut bir ifade yerine görselin hangi adımı kanıtladığını belirttiğinde daha yararlı olur. Belge kaynak fotoğrafı ve açıklamayı birlikte aktarır.

### 4.2 Kayıt, döküm ve düzenleme

Mikrofon ses işlemini kullanıcı başlattığında kullanılır. Kaydetme ve döküm aynı işlem değildir: kayıt cihazda kalır, Sürüm adayında AVAudioRecorder, 24 kHz, mono ve 48 kbps AAC kodlamalı .m4a yazar; kayıt üst sınırı 60 saniye, oynatma için alt sınır 0,3 saniyedir. Türkçe tanıma ise cihazın çevrimdışı desteğine ve izinlere bağlıdır. Destek yoksa otomatik çevrimiçi tanıyıcı kullanılmaz. Gürültü, telaffuz ve teknik terimler tanınan metni etkileyebilir; bu rapor doğruluk yüzdesi vermez. Dökümü gözden geçirmek, düzeltmek veya kullanmamak öğrenciye bırakılır [4, 7].

### 4.3 Taslak ve veri hareketi

Taslak, öğrencinin kısa girdisini günlük alanlarına düzenlemeye yardım eder; yeni bir olayın gerçekleştiğine kanıt oluşturmaz. Öğrenci ad, tarih ve teknik ifadeleri denetler. Kayıt ve ekler uygulamanın özel alanındadır; DOCX oluşturulurken onaylanmış metin ve fotoğraf seçilir. Dışa çıkan kopyanın nerede duracağına öğrenci sistem paylaşım ekranında karar verir. Ham ses Word’e aktarılmaz.

### 4.4 İlk sürümün mahremiyet sınırı

İlk sürümde hesap, reklam veya kullanım analitiği yoktur; App Store gizlilik beyanı geliştiricinin veri toplamadığını belirtir. Bu, cihazda hiçbir bilgi tutulmadığı anlamına gelmez. Uygulama işlev için staj günlüğünü cihazda saklar. İşletim sistemi yedekleri ve kullanıcının ayrıca kaydettiği DOCX kopyaları kendi ayarlarına bağlıdır. Mağaza ekran görüntülerinde ve ders örneğinde sentetik veri kullanıldı. Fiziksel inceleme kaydı ayrıca mahremiyet kontrolünden geçti; ilk çekim paylaşılmadı [5, 7, bölüm 13].

## 5. Word (DOCX) üretimi

### 5.1 Biçim kararı

Sabit PDF son görünümü koruyabilir fakat öğrenciye düzenleme hareket alanı bırakmaz. DOCX, kapak ve günlüklerin teslimden önce Word’de değiştirilmesini mümkün kılar. Uygulama bu seçimi yaparken Apple’a ve okula giden belgelerin işlevlerini ayırır: .ipa uygulama paketi, .docx öğrencinin ürettiği rapordur.

### 5.2 Belge üretim hattı

1. Staj, güncel günlükler ve ilgili fotoğraflar okunur.
2. Öğrenci, okul, bölüm, staj yeri ve tarih aralığıyla kapak yazılır.
3. Günlükler tarihe göre sıralanır. Her günlük başlığı yeni bir sayfadan başlar.
4. Dört alan, WordprocessingML’de başlık ve düzenlenebilir paragraf olarak oluşturulur.
5. JPEG’ler ayrı medya parçaları olarak arşive eklenir; ilişki kayıtları görselleri doğru paragrafa bağlar; açıklamalar biçimli metindir.
6. İçerik türleri, ilişkiler, stiller ve ana Word XML pakete yazılır. Oluşturma başarıyla bittiğinde geçici çıktı nihai yola taşınır.
7. Son dosya iOS paylaşım arayüzünde kullanıcıya sunulur.

### 5.3 Teknik ayrıntılar ve Word kanıtı

Üretici üçüncü taraf DOCX kütüphanesine ihtiyaç duymaz. word/document.xml, word/styles.xml, word/_rels/document.xml.rels ve word/media gibi parçalar belgeyi oluşturur. Kayıp veya geçersiz görsel, arşiv boyutu sınırı ve oluşturma hataları ayrı hata yollarıdır [3]. Her gün için yeni sayfa, uzun bir günün en fazla bir sayfaya sığdırıldığı anlamına gelmez.

Depodaki kayda göre sentetik bir staj ve iki günlükten oluşan örnek belge Windows’ta Word’de üç sayfa olarak açıldı. Görseller ve açıklamalar kontrol edildi; düzenlenen metin kaydedilip yeniden açıldığında değişiklik korundu [1]. Bu, her Word uyumlu uygulamanın veya her görsel boyutunun ayrı ayrı sınandığı iddiası değildir.

## 6. Doğrulama ve sınırlar

### 6.1 Kanıt tablosu yerine izlenebilir kontrol dizisi

- **Çekirdek otomatik test:** Depodaki ilk set 7/7 geçti. Kayıt yeniden açma, düzenleme ve silme; yazma hataları, takvim tarihi ve DOCX yapısı test edildi. Bu sayı ilk set içindir; daha sonraki adayın toplamı değildir [1, 2].
- **Sürüm adayı CI:** Swift kontrolleri, temel simülatör davranışı, mağaza görseli üretimi ve Release arşivi ilgili GitHub Actions kayıtlarında doğrulandı [5, 6].
- **Belge elle doğrulama:** Üretilen örnek Microsoft Word’de açıldı, incelendi, değiştirildi ve yeniden açıldı [1].
- **Mağaza doğrulaması:** IPA teslimi, derlemenin sürüme bağlanması ve Apple inceleme kuyruğu ayrı ayrı gözlendi.

### 6.2 Yeniden üretim

Depoyu indirip StajDefteri.xcodeproj projesini Xcode’da açın. Desteklenen bir iPhone veya iPad simülatörü seçin. Çekirdeği depo kökünden **swift test** ile sınayın. Sentetik bir staj ve iki günlük oluşturun, fotoğraf açıklaması ekleyin, uygulamayı kapatıp açın ve DOCX üretin. Word’de kapağı, kronolojiyi, görseli ve açıklamayı kontrol edin. Bir paragrafı değiştirin; yeniden açarak saklandığını doğrulayın. Bu adımlar yayın veya imzalama yetkisi gerektirmez.

### 6.3 Sınırlar ve ek test planı

İlk başvuru öncesi simülatör ağırlıklı sınama yapıldı. Apple 2.1 yanıtı için sonradan bir iPhone’da mikrofon, Türkçe döküm, kamera, günlük ve DOCX üretimi tek bir akışta gözlendi (bölüm 13). Uzun kayıt dayanımı nicel olarak ölçülmedi. Farklı gürültü koşullarında tanıma doğruluğu; VoiceOver; büyük metin; farklı iPad yönleri; tüm iOS 17+ sürümleri; bellek ve aşırı büyük rapor performansı için genellenmiş sonuç yoktur. Ek testte izinleri önce reddetmek, sonradan vermek, desteklenmeyen tanımayla yazılı geri dönüşü kontrol etmek ve Word kopyasını ikinci bir cihazda açmak önceliklidir. Android’de yerel kayıt ve destekli canlı Türkçe dikte vardır; kaydedilmiş sesi sonradan dökme, iOS ile eşdeğer değildir. Google Play yayını bu teslim kesitinde yoktur.

## 7. App Store hazırlığı ve imzalama

### 7.1 Mağaza kaydı

Mağaza adı **Staj Defterim**, kategori Eğitim ve mağaza metni Türkçe olarak hazırlandı. Pazarlama sürümü **1.0**, derleme numarası **1**. Ücretsiz fiyat seçildi; ilk sürüm reklamsız kalır. Destek ve gizlilik sayfaları bağlandı. İnceleme notlarında giriş gerekmediği, örnek staj ve gün oluşturulabildiği, Word çıktısı ve koşullu cihaz içi konuşma tanıma açıklandı. İnceleme iletişimi özel inceleme formunda tutuldu.

### 7.2 Görsel ve derecelendirme

Dört iPhone ve dört iPad görseli simülatörde gerçek uygulama ekranlarından, sentetik içerikle üretildi. Görseller stajlar, günlükler, düzenlenebilir taslak ve Word çıktısını kapsadı. Yaş anketinde uygulamanın özelliğine göre yanıtlar verildi; Apple **4+** derecelendirmesi hesapladı. İçerik hakları formunda uygulamanın üçüncü taraf içeriği sunmadığı veya erişime açmadığı belirtildi. Kullanıcının kendi günlük girdileri herkese açık bir sosyal akışta yayınlanmaz.

### 7.3 Yerel Mac olmadan Release arşivi

Kaynak, GitHub’ın barındırdığı macOS çalıştırıcısında derlendi. Release arşivinde Xcode 26.6 ve iOS 26.5 SDK kullanıldı; asgari hedef iOS 17 kaldı. SDK derleme araçlarının platform sürümünü, asgari hedef uygulamanın desteklemeyi amaçladığı en eski sistemi ifade eder [6]. Derleme ile imzalama ayrı adımdır: derleme çalıştırılabilir paketi üretir, imza paketin kimliğini ve bütünlüğünü doğrulanabilir kılar.

### 7.4 İmza ve yükleme

Apple dağıtım sertifikası geliştirici kimliğini, App Store profili ise ilgili uygulama ve dağıtım izinlerini bağlar. İmzalı IPA’da mimari, imza/profil eşleşmesi ve ZIP bütünlüğü kontrol edildi. Hesap doğrulaması, mağaza değişikliklerinin yetkili hesapta yapılması için ayrı bir aşamadır. Dağıtım dosyaları ve kimlik doğrulama malzemesi kaynak depoya veya bu belgeye yazılmadı. Depoda elle tetiklenebilen alternatif bir yükleme iş akışı bulunur; fiilî teslim Apple’ın paket yükleme arayüzüne doğrudan yapıldı [6, 8].

## 8. İnceleme başvurusu ve güncel durum

### 8.1 Yükleme, ekleme ve gönderim ayrımı

1. İmzalı IPA Apple’a aktarıldı ve teslimin başarılı olduğu bildirildi.
2. Apple, iOS 26.5 SDK için **ITMS-90725** uyarısı gönderdi. E-posta başarılı teslimi teyit etti; Nisan 2027’den itibaren yeni SDK gerekeceğini bildirdi. Bu bir ret değildi.
3. İşlenen 1.0 (1), App Store Connect’te mevcut iOS sürümüne bağlandı. Zorunlu iletişim, ücretsiz fiyat, yaş ve içerik hakları alanları tamamlandı.
4. **Add for Review** sürümü inceleme taslağına ekledi. **Submit for Review** başvuruyu Apple’a gönderdi.
5. Panelde **1 Item Submitted** ve sürüm durumunda **Waiting for Review** birlikte gözlendi. Bu aşama “In Review”, “Approved” veya “Published” değildir.

### 8.2 Güncel kesit · 10 Aralık 2026

**Doğrulandı:** 7 Aralık’ta Apple, ilk başvurudan sonra 2.1 kapsamında ek bilgi ve fiziksel iPhone videosu istedi; aynı Derleme 1 yeniden gönderildi. 10 Aralık 2026’da Derleme 3, tek günlük DOCX ve klavye davranışı değişiklikleriyle onun yerini aldı. İlk yeni durum **Waiting for Review** idi. Aynı gün 17.09 TSİ’de onay bildirimi, 17.18 TSİ’de mağaza karşılama e-postası geldi. Son panel durumu **Ready for Distribution**, listelenen paket **3** ve [Türkiye mağaza kaydı](https://apps.apple.com/tr/app/staj-defterim/id6843823793) halka açık. Bu anlar kesin yayına çıkış saati veya tüm ülkelerde kurulum kanıtı değildir. Bölüm 10–13 ilk vaka incelemesini, bölüm 14 son değişiklikleri anlatır.

### 8.3 SDK uyarısının anlamı

Uyarı, mevcut paketin ilerlemesini engellemedi; daha sonraki yüklemeler için o tarihte yürürlükte olan Apple şartını yeniden doğrulamak gerekir. Uyarıda Nisan 2027 için iOS 27 SDK geçişi belirtilmiştir. Sonraki arşivde güncel çalıştırıcı imajı ve Xcode sürümü seçilmeli, gerçek SDK raporlanmalı ve normal testler tekrar koşulmalıdır. Paket üst bilgisini elle değiştirmek SDK geçişi değildir. Asgari işletim sistemi hedefi, güncel SDK ile derleme gereksiniminden farklıdır.

## 9. Sonuç, sonraki sürüm ve kaynaklar

### 9.1 Sonuç

Staj Defterim, saha notu ile düzenlenebilir teslim belgesi arasına tekrarlanabilir bir mobil akış koydu. Öğrenci günleri ayrı tutabilir, eklerin bağlamını koruyabilir, taslağı denetleyebilir ve Word’e verebilir. SwiftUI ile çekirdeği ayırmak veri ve belge davranışının test edilmesini kolaylaştırdı. Yerel saklama tercihi çalışma biçimini sadeleştirdi; bunun karşılığı bulut eşzamanlamasının ve tüm cihazlarda koşulsuz ses dökümünün bulunmamasıdır. Dağıtımda temel öğrenim, çalışan kod, imzalı paket, başarılı yükleme, başvuru, onay ve yayının farklı sonuçlar olduğunu uygulamalı olarak görmektir.

### 9.2 Yayın sonrası plan

İlk sürüm Türkçe, ücretsiz ve reklamsız kalır. Mağaza yayını doğrulandıktan sonra İngilizce arayüz ve mağaza metni, Word kapak ve günlük başlıkları, hata/izin metinleri ile reklam entegrasyonu planlanmıştır. İngilizce ses tanıma ayrı doğrulama gerektirir. Reklam yerleşimi ve gizlilik beyanı yeniden değerlendirilecek; Word oluşturma akışını engellememek öncelik olacaktır. Bunlar ilk sürümün mevcut özellikleri değildir.

### 9.3 Kaynaklar ve kanıtlar

- **[1]** [Proje deposu ve README](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama)
- **[2]** [Swift çekirdek testleri](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809/Tests/StajDefteriCoreTests)
- **[3]** [iOS sürüm adayı çekirdek kaynakları](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809/Sources/StajDefteriCore)
- **[4]** [Ses kaydı ve taslak geliştirme kaydı](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/pull/2)
- **[5]** [Simülatör ve mağaza görselleri çalıştırması](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47719192266)
- **[6]** [iOS CI](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47719192163) ve [Release arşivi](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47722447706)
- **[7]** [Gizlilik politikası](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/GIZLILIK.md) ve [destek](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/DESTEK.md)
- **[8]** [Apple · Upload builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)
- **[9]** [Apple · App Review](https://developer.apple.com/app-store/review/)
- **[10]** [Apple · Upcoming Requirements](https://developer.apple.com/news/upcoming-requirements/)

- **[11]** [Apple · Reply to App Review messages](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/reply-to-app-review-messages/)
- **[12]** [Apple · App and submission statuses](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-submission-statuses/)
- **[13]** [Apple · Enabling Developer Mode on a device](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
- **[14]** [Apple · Create a development provisioning profile](https://developer.apple.com/help/account/provisioning-profiles/create-a-development-provisioning-profile/)

Başvuru durumu ve SDK e-postası proje hesabında gözlenen birincil olaylardır. Özel panel ve e-posta içerikleri burada yayımlanmamıştır.

## 10. İlk fikirden ilk başvuruya izlenebilirlik

### 10.1 Problem, tasarım kararı ve kabul ölçütü

Gözlenen başlangıç problemi, staj sırasında dağınık toplanan notların ve fotoğrafların teslimden önce doğru günlerle yeniden eşleştirilmesidir. Çözümün kapsamı genel bir not defteri yerine staja özgü veri modeliyle sınırlandı: bir staj, takvim günleri ve her güne bağlı açıklamalı ekler. Doğrulanabilir kabul ölçütü, kaydın yeniden açıldığında doğru tarihle görünmesi ve o günün içeriğinin Word’de düzenlenebilir olarak bulunmasıydı. Hesap ve bulut eşitleme eklenmemesi çevrimdışı kullanım ve verinin geliştiriciye gitmemesi hedefleriyle uyumludur; karşılığında cihazlar arasında otomatik aktarım sunulmaz.

### 10.2 Geliştirme sırası ve alternatifler

İlk çekirdek stajı, tarihli günlüğü, görseli ve Word çıktısını bağladı. Ses kaydı, cihazda Türkçe tanıma ve düzenlenebilir taslak daha sonra eklendi. Ham ses ile kullanıcı tarafından kabul edilen döküm ayrıldı; belgeye yalnızca onaylanan metin ve ilgili görseller aktarılır. Bu tasarımın işlevsel amacı yeniden yazmayı azaltmaktır; zaman kazancı deneysel olarak ölçülmedi. Çekirdek ile SwiftUI arayüzünün ayrılması, kayıt, tarih ve DOCX kurallarını simülatör olmadan test etmeyi sağladı [1–4].

### 10.3 Testten mağaza adayına geçiş

Kaynak ve çekirdek testleri, simülatörde mobil akış ve Word’de belgeyi yeniden açma birbirini tamamlayan üç kanıttır. Belge kontrolü, XML’in üretilmesinin tek başına Word’de doğru görünüm ve düzenleme anlamına gelmediğini sınadı. Mağaza hazırlığında aynı adaydan gerçek uygulama ekranları simülatörde sentetik verilerle üretildi; ürün metni, destek/gizlilik bağlantıları, yaş derecelendirmesi ve fiyat App Store Connect’e kaydedildi. Kişisel Mac bulunmadığından macOS CI arşivi kullanıldı. Dağıtım imzasından sonra yükleme ve sunucu işlemesi doğrulandı; işlenen derleme sürüm kaydına seçilmeden incelemeye başvurulmadı [5–9].

### 10.4 Yükleme bildirimi ve inceleme kararı

SDK uyarısı, ilk yüklemenin tamamlandığına ilişkin teknik bildirimle birlikte geldi; uygulamanın işlevlerini değerlendiren 2.1 inceleme kararı daha sonra ayrı bir kanaldan geldi. Bu iki olayın birbirinden ayrılması, gereksiz yeniden derlemeyi önledi. İlk başvuruyla kabul edilen dosya ile sonraki başvuruya eklenen ekran kaydı da farklı ürünlerdir: ilki çalıştırılabilir paket, ikincisi aynı sürümün kullanımını anlatan kanıttır.

## 11. Apple 2.1 geri bildirimi ve yanıt planı

### 11.1 İlk değerlendirmede ne oldu?

İmzalı iOS/iPadOS **1.0 (1)** App Store Connect’e yüklendi ve ilk incelemeye alındı. Apple panele **Guideline 2.1 – Information Needed – New App Submission** gerekçesiyle bu başvuruyu reddedilmiş olarak kaydetti. Bildirim ek bilgi ve gerçek cihazdaki olağan iş akışının videosunu istiyordu. Bu, yeni bir SDK uyarısı değildi; kaldırılması istenen bir özellik veya doğrulanmış uygulama hatası olarak yorumlanmadı. Daha önce hazırlanan simülatör mağaza görselleri işlevsel ekranları tanıtıyordu, ancak fiziksel kayıt koşulunu sağlayamıyordu [9, 11, 12].

### 11.2 Yedi bilgi başlığı

Yazılı yanıt, inceleme iletisindeki başlıkları sırayla karşıladı:

1. **Fiziksel cihaz kanıtı:** iPhone’da uygulamanın başlatılmasıyla başlayan gerçek ekran kaydı ve olağan iş akışı. Telefon modeli iPhone 16 olarak kaydedildi; doğrulanmamış işletim sistemi sürümü rapora yazılmadı.
2. **Amaç ve kitle:** Staj öğrencilerinin not ve fotoğraflarını tarihli kayıtlara, ardından düzenlenebilir okul raporuna dönüştürme.
3. **Kurulum ve inceleme yolu:** Örnek staj ve günlük oluşturma, kayıt ve DOCX üretimi için kimlik bilgisi, hesap veya örnek dosya gerekmediği.
4. **Hizmet ve araçlar:** Kaydın ve belge üretiminin cihaz içi olduğu, isteğe bağlı Türkçe tanımanın desteklenen cihazda Apple Speech ile çevrimdışı yürüdüğü, kamera ve fotoğraf erişiminin kullanıcı tarafından başlatıldığı.
5. **Bölgesel davranış:** Temel işlevlerin mağaza bölgeleri arasında değişmediği, ilk arayüzün Türkçe ve tanımanın cihaz desteğine bağlı olduğu.
6. **Düzenlemeye tabi veya korumalı içerik:** Uygulamanın düzenlemeye tabi hizmet veya dağıtılan üçüncü taraf korumalı içerik sunmadığı. Özel günlük verisinin genel bir paylaşım akışı olmadığı.
7. **Satın alma:** İlk sürüm ücretsiz ve reklamsız; uygulama içi satın alma ve abonelik yok.

### 11.3 Kanıtın nereye konacağı

Apple, yanıtı mevcut inceleme konuşmasında ve gelecekte erişilebilmesi için sürümün **App Review Information → Notes** alanında istedi. Kanıt paketi, özel inceleme iletişimi için tasarlandı; öğretim raporuna veya herkese açık depoya ham medya alınmadı.

## 12. Fiziksel iPhone’a kurulum

### 12.1 İlk dağıtım yolunun denenmesi

Mevcut 1.0 (1) derlemesi kurulum için yalnızca ilgili iç test grubuna eklendi. App Store Connect davet durumunu gösterdi. Ancak bir yeniden gönderime rağmen davetin posta kutusuna ulaştığı doğrulanamadı. Panelde “davet edildi” görünmesinin e-posta teslimi veya cihaz kurulumu anlamına gelmediği burada ortaya çıktı. Fiziksel inceleme kanıtı gecikmesin diye mevcut sertifikaları ve mağaza adayını değiştirmeyen cihaz odaklı yol seçildi.

### 12.2 Kayıt ve imza için iki ayrı yetki

Kullanıcının iPhone’u cihaz kayıt akışıyla doğrulandı ve Apple Developer hesabına kaydedildi. İzin verilen App Store dağıtım sertifikası kotası doluydu; var olan dağıtım sertifikaları iptal edilmedi. Yerel olarak oluşturulan sertifika isteğiyle ayrı **Apple Development** sertifikası alındı. Ardından yalnızca bu uygulama kimliği ve doğrulanmış iPhone’u içeren geliştirme sağlama profili oluşturuldu. Cihazın hesaba kaydı tek başına kurulum değildir; profil ve imza cihaza hangi uygulamanın kurulabileceğini belirler [13, 14].

### 12.3 Adayın doğrulanması ve güvenli teslimi

Aynı 1.0 (1) adayının macOS CI tarafından üretilmiş iPhoneOS arm64 ikilisi kullanıldı; işlevsel kaynak değiştirilmedi. Yerel imzalamada sertifika ile anahtarın, uygulama kimliği ile profilin eşleşmesi; IPA arşivinin ve profil imzasının bütünlüğü kontrol edildi. İmzalı dosya kullanıcıya özel kanaldan iletildi. Profili içeren paketin herkese açık yayımlanması gereksizdi. Bu test IPA’sı Apple’a daha önce teslim edilmiş dağıtım IPA’sının yerine yüklenmedi; yalnızca doğrulanmış cihazda gösterim için kullanıldı.

### 12.4 Windows + USB ve Developer Mode

iPhone veri aktarabilen USB-C kablosuyla Windows’a bağlandı, kilidi açık tutuldu ve bilgisayara güven verildi. Apple Aygıtları’nda görülen telefon, MSYS2 **UCRT64** ortamındaki **ideviceinstaller** ile hedeflendi. Kurulum aracının önceden yüklenmesi ile IPA’nın Windows’un İndirilenler klasörüne kaydedilmesi ayrı gereksinimlerdi: “komut bulunamadı” ve “dosya yok” mesajları, aracın ve dosyanın varlığı ayrı kontrol edilerek teşhis edildi. Dosya doğru klasöre kaydedilip kurulum yeniden çalıştırıldığında uygulama simgesi göründü.

iPhone ilk açılışta geliştirme imzası için **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** istedi. Cihaz yeniden başlatıldı, ikinci onay kullanıcı tarafından verildi ve uygulama fiziksel iPhone’da açıldı. Bu adım geliştirici imzalı test paketine özgüdür; App Store’dan normal kurulum yapacak öğrencilerden Geliştirici Modu açmaları istenmez [13].

## 13. Ekran kaydı, yeniden gönderim ve sınırlar

### 13.1 Kayıt üretimi ve seçim

İlk kayıt yaklaşık **6 dakika 27 saniye** sürdü; açılışı, günlük akışını ve Word çıktısını gösterse de kişisel öğrenci bilgisi, özel bildirim ve fotoğraf arşivi görünüyordu. Bu kayıt Apple’a iletilmedi. Tekrar çekim daha kısa bir akışa odaklandı; öğrenci numarası yerine örnek numara kullanıldı, özel bildirim gösterilmedi. İkinci kayıtta başlatma, staj tanımı, tarihli günlük, ses notunun Türkçe metne dönüşmesi, kameradan örnek görsel, taslak, kayıt ve Word belgesinin hazırlanması bulunuyordu. Dosya, erişimi kısıtlı özel klasör üzerinden alındı.

### 13.2 Mahremiyet ve medya doğrulaması

Yüklemeden önce dosyanın açılabildiği, başlatma ve farklı işlem basamaklarının görüldüğü, Word belgesi hazır ekranına varıldığı doğrulandı. Paylaşım ekranının kişisel kişi önerileri gösterdiği fark edildi. İnceleme kopyası bu ekran açılmadan önce bitirildi. Uygulama içindeki adımlar kesilmeden yaklaşık **2 dakika 21 saniye** korundu; ayrı ses kanalı ve üst veriler aktarılmadı. Konuşmanın döküldüğü adım arayüzde görülebiliyordu. Fiziksel kayıt mağaza tanıtım videosu yerine geçirilmedi ve inceleme eki halka açılmadı.

### 13.3 Panelde izlenen işlem sırası

1. Mevcut **2.1** inceleme konuşması açıldı. Yedi başlıklı İngilizce açıklama yazıldı ve fiziksel iPhone kaydı eklendi.
2. Gönderimden sonra ikinci iletinin ve video dosyası adının konuşmada göründüğü doğrulandı.
3. Aynı açıklamalar sürümün **App Review Information → Notes** alanına işlendi ve video bu bölümün inceleme ekine de eklendi. Ek ve not ayrı ayrı doğrulandı. İnceleme kanıtı mağaza görsellerinin veya mevcut ikilinin yerine konmadı.
4. **Update Review** ile sürüm incelemeye hazır duruma getirildi. Ardından **Resubmit to App Review** kullanıldı. 7 Aralık 2026’da saat yaklaşık **23.28 Türkiye saati** itibarıyla panelde 1.0 (1) için **Waiting for Review** görüldü.

### 13.4 Sonuçların yorumlanması

Gerçek iPhone’da tek bir akışın çalıştığı gözlendi; bu, bütün iPhone ve iPad modelleri, gürültü koşulları, izin kombinasyonları ve erişilebilirlik seçenekleri için kapsamlı test değildir. 7 Aralık’ta aynı Derleme 1 yeniden inceleme kuyruğuna alındı. Daha sonraki Derleme 3 başvurusu bölüm 14’te ayrı kaydedildi. Derleme 1 için bu kesitte Apple onayı veya mağaza yayını yoktu; Derleme 3’ün sonraki onayı bölüm 14’te belgelenir. Operasyonel sonuç açıktır: test daveti, uygulama kurulumu, fiziksel kullanım kanıtı, inceleme yanıtı, yeniden gönderim ve yayın farklı durumlardır. Her biri kendi gözlemiyle doğrulanmalıdır.


## 14. Yeni özellikler, Derleme 3 ve bölge ayarları

### 14.1 İkinci aday neden yapıldı?

İlk sürümün temel ürün kararı değişmedi: uygulama Türkçe, ücretsiz, reklamsız ve hesapsız. Ancak öğrencinin her işlem için tüm stajı Word’e aktarması gereksizdi. Tek bir günlük üzerinde düzeltme isteyen veya o güne ait kanıtı paylaşan öğrenciye daha dar bir çıktı gerekti. Ayrıca kısa formda klavyeyi kapatmak için kaydırma hareketi beklenen biçimde çalışmıyordu. Bu iki iş farklı katmanlara aitti: belge kapsamı veri ve dışa aktarım akışına, klavye kapanışı kullanıcı arayüzüne.

### 14.2 Tek günlük DOCX: kapsamı veri okumasından önce belirleme

Yeni arayüzde stajın içinden **Word’e aktar** seçilir. Kullanıcı kaydedilmiş bir günü ya da tüm stajı seçer. Tek günlük seçimde belgeye yalnızca o günün kaydedilmiş metni, fotoğrafları ve açıklamaları girer; başka tarihteki ekler yüklenmez. Dosya seçilen tarihle adlandırılır. Toplu seçenek eskisi gibi kapak ve tarih sıralı günlükler üretir. Word çıktısı uygulama veritabanının üzerine yazmaz; kullanıcı DOCX kopyasını bağımsız düzenler veya paylaşır. Ham ses dosyası belgeye gömülmez.

Aktarımı yalnızca arayüzde listeyi filtreleyerek yapmak yeterli değildir; kullanıcıya gösterilen kapsam ile belge üreticisinin okuduğu veri aynı olmalıdır. GitHub’daki geliştirme değişikliği tarih, içerik, medya kapsamı, eksik günlük, diğer bir güne ait eksik fotoğraf ve toplu çıktı senaryolarını ayrı ayrı ele alır. Böylece tek günlük belge, başka güne ait dosya sorunundan etkilenmemelidir. [Tek günlük Word ve klavye geliştirmesi](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/pull/6).

### 14.3 İlk klavye çözümü kabul ölçütünü karşılamadı

Derleme 2 adayı için tek günlük Word akışı ve belge içeriği olumlu sonuç verdi; kısa staj formundaki kaydırma hareketi ise iPhone simülatöründe beklenen klavye kapanışını doğrulamadı. Uygulamanın açılması veya Word testinin geçmesi klavye davranışını kanıtlamadığından, bu adayın başarılı sonuçları ayrı kaydedildi fakat paket Apple incelemesine gönderilmedi.

Sonraki aday, staj, günlük, taslak ve konuşma metni formlarında iOS’un doğal etkileşimli klavye kapatmasını kullandı. Klavye aşağı sürükleme hareketini takip eder. Ekrana fazladan tutamaç veya kalıcı boşluk konmadı; kayıt kuralları ve metin içeriği değiştirilmedi. Bu değişiklik, yeni davranışı desteklerken formun görsel düzenini sade tutar. [Derleme 3 adayının başarılı iOS kontrolü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/48418018320).

### 14.4 Kanıt matrisi: her aşama kendi sonucunu verir

- **Derleme 1 / önceden gönderilen sürüm:** 2.1 incelemesine fiziksel iPhone ekran kaydı ve yazılı açıklamayla yanıt verildi. Kayıt yalnız önceki sürümün temel işlevlerini gösterir.
- **Derleme 2 / geliştirme adayı:** Tek günlük Word doğrulandı; kısa form klavye kontrolü yeterli değildi. Bu paket incelemeye gönderilmedi.
- **Derleme 3 / son iOS başvurusu:** Yeni adayın simülatör ve belge kontrolleri tamamlandı. Dağıtım imzalı paket Apple’a ulaştırıldı, seçilebilir olduktan sonra eski inceleme başvurusu çekildi ve yalnız 3 numaralı paket seçilerek gönderildi.
- **Açık doğrulama sınırı:** Yeni Word kapsamı ve klavye jesti için gerçek telefon testi raporlanmadı. Önceki fiziksel kayıt yeni özellikleri kanıtlamaz; onay veya mağaza yayını da yeni özelliklerin tarafımızdan fiziksel cihazda sınandığını göstermez.

### 14.5 Sürümün inceleme ve yayın durumu

10 Aralık 2026 yaklaşık 01.57 TSİ’de iOS 1.0 (3) incelemeye gönderildi ve **Waiting for Review** görüldü. İlk başvuruda elle yayın seçiliydi. Aynı gün 17.09 TSİ’de onay e-postası ve 17.18 TSİ’de mağaza karşılama e-postası kaydedildi. App Store Connect’te 1.0 sürümü **Ready for Distribution**, bağlı paket **3** olarak doğrulandı. [Türkiye App Store sayfası](https://apps.apple.com/tr/app/staj-defterim/id6843823793) halka açık bulundu. E-postaların saatleri kesin yayına çıkış saati değildir.

Çin ana karası hariç 174 ülke ve bölge seçildi. AB için ticari olmayan geliştirici beyanı kaydedildi. Almanya ve Fransa dağıtım tablosunda **Available** olarak görüldü; bu bölge ayarı, 174 bölgenin her birinde indirmenin ayrı ayrı sınandığı anlamına gelmez. Flutter Android geliştirmesi bu iOS incelemesinden ayrıdır ve Google Play’e gönderilmemiştir. [Staj Defterim yayın günlüğü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/ders/YAYIN-DURUMU.md).

## 15. Kaynaktan mimari inceleme

### 15.1 Ekran sınırı ve enjekte edilen davranış

`JournalViews.swift` içinde yaklaşık 196–205. satırlarda `EntryEditor` bir `.sheet` içine yerleştirilir. Ekran `loadPhoto`, `loadAudio` ve `save` closure’larını alır. Üst görünüm `journal.save(entry, in: internship.id, photos: photos, audio: audio)` çağrısıyla kaydın hangi staja ait olduğunu bağlar. Editörün aktör, disk yolu veya bütün staj listesi hakkında bilgi sahibi olması gerekmez. Bu, arayüz düzeyinde davranış enjeksiyonudur; çekirdekte her bileşenin protokol üzerinden soyutlandığı anlamına gelmez.

`StajDefteriApp.swift` 65–68. satırlarda `JournalModel`, asenkron depo sonucu geldiğinde `internships` listesine atama yapar. Model ana aktöre bağlıdır. Swift Foundation katmanındaki `JournalStore` ayrı bir actor’dır. Böylece UI güncellemesi işi ve kalıcı yazım işi aynı sorumluluğa sıkışmaz. Başarısız async sonuç UI listesinin yeni, var olmayan bir kayıt setine geçirilmesini engeller.

### 15.2 Kimlik, gün anahtarı ve silme sırası

`Models.swift` içindeki `LocalDate` bir zaman damgası değil, (yıl, ay, gün) üçlüsüdür. Karşılaştırma bu üçlünün sırasıyla yapılır. Dışa aktarımda kullanılan ISO biçimi YYYY-AA-GG’dir. Bu seçim yerel günün saat dilimi değişiminde başka bir güne kaymasını engeller; zaman damgası gerektiren olayların yerini tutmaz. Günlük UUID’si kimlik, `LocalDate` ise gün kuralıdır. `JournalStore.saveEntry`, yalnız farklı UUID’li bir günlük aynı tarihteyse eklemeyi reddeder; aynı kaydın düzenlenmesine izin verir.

Medya kimliği ile dosya ilişkisini doğrulayan adımlar sıralıdır. Yeni JPEG ve ses dosyaları önce yazılır, sürümlü JSON dizini sonra atomik olarak değiştirilir, eski referanssız medya ancak başarılı yazımdan sonra temizlenir. Hata yolunda işlemde yeni oluşturulan medya kaldırılmaya çalışılır. Böylece uygulama normal hata senaryosunda mevcut geçerli kayıtları koruyabilir. Bu yaklaşımı çok dosyalı, bütün çökme senaryolarını kapsayan bir veritabanı transaction’ı olarak nitelemiyoruz. Büyük kayıt setinde her değişiklikte JSON’un yeniden yazılması maliyetli olabilir.

### 15.3 Ses, taslak ve ağ sınırı

`JournalAudio.swift` 181–186. satırlarda `SFSpeechURLRecognitionRequest` oluşturulur ve `requiresOnDeviceRecognition` etkinleştirilir. Kaydı saklamak ve dökümü oluşturmak ayrı işlemlerdir. Destek/izin yoksa kayıt erişilebilir, kullanıcı metni elle girer. `JournalDraft`, notu mevcut gün alanlarıyla ve varsa kullanıcıya ait dökümlerle birleştirir; doğrulanmamış olay üreten bir model çağrısı yoktur. Açıklama ve iş alanları düzenlendikten sonra öğrenci taslağı uygular.

## 16. DOCX hattında veri kapsamı ve sürüm kanıtı

### 16.1 Seçimi en erken katmanda uygula

`StajDefteriApp.swift` 90–97. satırlarda `entryID: UUID? = nil` dışa aktarma yönteminin kapsam girişidir. `nil` toplu belgeyi, belirli UUID `.singleDay` biçimini seçer. `JournalStore.exportSnapshot`, `JournalStore.swift` 171–184. satırlarda stajın günlüklerini önce seçili UUID’ye indirger; fotoğrafları bundan sonra okur. Yanlış UUID’de `entryNotFound` fırlatılır, kapsam sessizce tüm kayıtlara genişletilmez. Başka güne ait okunamayan dosya tek gün aktarımının veri kapsamına girmez. Word üretimi bu fotoğraflı anlık görüntü alındıktan sonra ayrı görevde başlar.

### 16.2 Belge biçimi ve paylaşım sözleşmesi

`DOCXExporter` belge gövdesi ve düzen ilişkilerini üretir; `DOCXArchive` bunları ZIP kapsayıcısına yazar. WordprocessingML metin alanları düzenlenebilir; görseller pakete gömülen medya parçalarıdır. Tek günlük belge tarihle adlandırılır. Toplu belgede kapak ve günlükler arası sayfa başlangıcı korunur. Arayüz geçerli çıktı URL’si oluşmadan paylaşım düğmesi sunmaz; üretim başarısızsa kullanıcı hata görür ve yeniden deneyebilir. Dışa aktarılan dosyanın Word’de açılıp değiştirilmesi uygulamadaki özgün günlüğü değiştirmez.

### 16.3 Kısa form hatası ve gerekçeli düzeltme

`JournalEditors.swift` 595–602. satırlarda köprü, üst görünümleri dolaşıp Form’un en yakın `UIScrollView` nesnesini bulur. Etkileşimli `keyboardDismissMode`, dikey esneme `alwaysBounceVertical` ve `bounces` yapılandırılır. Uzun formda normal kaydırma zaten vardır; kısa formun da çekişi kayda alabilmesi düzeltmenin esas gerekçesidir. Kullanıcıya ayrı bir tutamaç eklenmedi. Yeni hareketin kaydırma hiyerarşisi ve işletim sisteminin davranışlarıyla ilişkili olması, simülatör ile fiziksel cihaz kanıtının aynı sayılmaması gerektiğini açıklar.

### 16.4 Teknik savunma ve yayın izlenebilirliği

- **Kod incelemesi**: sabit kaynak revizyonu [b28de7c](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/b28de7c1851e17b5540a91008943b52f0b310671). Hangi satırın hangi iddiayı desteklediği [ders PDF’sinde](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/ders/Staj-Defterim-Ders-Sunumu.pdf) dip bağlantılarla gösterilir.
- **Çekirdek kontrol kapsamı**: `Tests/StajDefteriCoreTests` içinde tarih ve kayıt kimliği, diskten geri açma, yazma hatasından toparlanma, tek günlük medya kapsamı, Word belge yapısı ve ses/taslak davranışı ayrı kaynak dosyalardadır. `testSingleDayKeepsOnlySelectedSavedTextAndPhotoWithNoCover` doğru kapsamı, `testBadPhotoLeavesNoPartialOutputOrStagingFile` yarım belge kalmamasını, `testInvalidSingleDayScopeDoesNotGenerateAnExport` geçersiz kapsamın reddini sınar.
- **Arayüz ve arşiv kanıtı**: `Tests/StajDefteriUITests/FirstReleaseUITests.swift` ve [başarılı iOS CI çalıştırması](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/48418018320). `testWordExportsThroughBothChoices` ve `testDragToDismissPreservesShortAndLongEdits` bu iki UI akışını ayrı kontrol eder. Simülatör kanıtını bütün gerçek cihazlarda geçer diye yorumlamıyoruz; fiziksel 2.1 kaydı eski paketindir.
- **Başvuru kontrolü**: 1.0 (2) sorunlu aday incelemeye gönderilmedi; 1.0 (3) Apple onayından sonra Ready for Distribution oldu. [Türkiye App Store](https://apps.apple.com/tr/app/staj-defterim/id6843823793) erişimi, [yayın günlüğü](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/blob/main/docs/ders/YAYIN-DURUMU.md) ise aşama ve kanıtların tarihlerini gösterir.
