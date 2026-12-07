# Staj Defterim
## Çevrimdışı staj günlüğü ve düzenlenebilir Word çıktısı

**Mobil Uygulama Geliştirme · Proje Raporu**  
**Hazırlayan:** Burak Şanlı  
**Durum kesiti:** 7 Aralık 2026 · iOS/iPadOS 1.0 (1)

### Öz

Staj öğrencileri gün içinde kısa notlar ve fotoğraflar toplar; teslim sırasında bu malzemeyi tekrar düzenlemesi, doğru günlerle eşleştirmesi ve düzenlenebilir bir belge hazırlaması gerekir. Staj Defterim, bu iki işi aynı akışta birleştiren çevrimdışı bir mobil uygulamadır. Öğrenci stajını tanımlar, tarihli kayıt oluşturur, metin ve açıklamalı fotoğraf ekler, isterse ses kaydeder ve desteklenen cihazlarda Türkçe döküm alır. Kullanıcı taslağı denetler ve seçilen stajın günlüklerini Word belgesine aktarır.

iOS istemcisi SwiftUI ile, temel veri ve belge işlevleri Foundation tabanlı Swift paketiyle geliştirildi. Kayıt ve belge davranışı otomatik testlerle, temel mobil akışlar simülatörle, bir örnek belge Microsoft Word ile değerlendirildi. Fiziksel cihazda mikrofon, kamera, tanıma doğruluğu ve erişilebilirlik kapsamlı biçimde ölçülmedi. İmzalı 1.0 (1) paketi App Store Connect’e teslim edildi; 7 Aralık 2026 itibarıyla durum **Waiting for Review**. Bu rapor onay veya yayın gerçekleştiğini ileri sürmez.

**Anahtar sözcükler:** SwiftUI, çevrimdışı saklama, konuşma dökümü, DOCX, App Store Connect.

### Okuma haritası

1. Problem ve proje hedefi · 2. Gereksinimler ve örnek akış · 3. Mimari ve veri modeli · 4. Ses, fotoğraf, taslak ve mahremiyet · 5. Word üretimi · 6. Doğrulama · 7. App Store hazırlığı ve imzalama · 8. İnceleme başvurusu ve durum · 9. Sonuç ve kaynaklar.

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
- **G5 · Belge:** Stajın güncel metni ve açıklamalı fotoğraflarından kapaklı ve düzenlenebilir DOCX üretimi. Ham ses belgeye gömülmez.

### 2.2 Nitelik gereksinimleri

**Güvenilirlik:** Yazma hatasında önceki geçerli kaydın korunması. **Mahremiyet:** Günlük içeriğinin geliştirici sunucusuna gönderilmemesi. **Uyumluluk:** iOS/iPadOS 17 ve üzerinin hedeflenmesi. **Kullanılabilirlik:** İzin reddedilirse yazılı akışın açık kalması. **İzlenebilirlik:** Kaynak kodu, test ve dağıtım kanıtlarının birbirinden ayırt edilebilmesi.

### 2.3 Sentetik kullanım senaryosu

Öğrenci “Örnek Atölye Stajı” açar ve bir takvim günü seçer. “Test verisiyle liste ekranını kontrol ettim” ifadesini iş bölümüne, izlediği adımları yöntem bölümüne, gerçek gözlemini sonuç bölümüne yazar. Fotoğrafa hangi testi gösterdiğini açıklayan bir başlık ekler. Dilerse ses kaydını döktürür; terimleri denetler ve düzenlenebilir taslağı uygular. Son olarak **Word belgesi oluştur** işlemini seçer ve belgeyi sistem paylaşım arayüzünden istediği hedefe kaydeder.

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

İlk sürümde hesap, reklam veya kullanım analitiği yoktur; App Store gizlilik beyanı geliştiricinin veri toplamadığını belirtir. Bu, cihazda hiçbir bilgi tutulmadığı anlamına gelmez. Uygulama işlev için staj günlüğünü cihazda saklar. İşletim sistemi yedekleri ve kullanıcının ayrıca kaydettiği DOCX kopyaları kendi ayarlarına bağlıdır. Ekran görüntülerinde, testlerde ve ders örneğinde gerçek öğrenci veya kurum verisi kullanılmadı [5, 7].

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

Fiziksel cihazla mikrofon, kamera ve uzun kayıt testleri uygulanmadı. Farklı gürültü koşullarında tanıma doğruluğu; VoiceOver; büyük metin; farklı iPad yönleri; tüm iOS 17+ sürümleri; bellek ve aşırı büyük rapor performansı için genellenmiş sonuç yoktur. Ek testte izinleri önce reddetmek, sonradan vermek, desteklenmeyen tanımayla yazılı geri dönüşü kontrol etmek ve Word kopyasını ikinci bir cihazda açmak önceliklidir. Android’de yerel kayıt ve destekli canlı Türkçe dikte vardır; kaydedilmiş sesi sonradan dökme, iOS ile eşdeğer değildir. Google Play yayını bu teslim kesitinde yoktur.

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

### 8.2 Kesit · 7 Aralık 2026

**Doğrulandı:** İmzalı 1.0 (1) teslim edildi ve inceleme için kuyruğa alındı. **Bekleniyor:** Apple incelemesinin başlaması/bitmesi, olası değişiklik talepleri ve onay. **Doğrulanmadı:** Mağazada görünürlük veya indirme. Apple onayından sonra dağıtım seçenekleri ve gerçek mağaza görünürlüğü kontrol edilir. Mağaza bağlantısı, ürün gerçekten görünür olduğunda belirtilir. Bu rapor takip edilmesi gereken durumları tamamlanmış iş olarak kaydetmez [9, 10].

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

Başvuru durumu ve SDK e-postası proje hesabında gözlenen birincil olaylardır. Özel panel ve e-posta içerikleri burada yayımlanmamıştır.
