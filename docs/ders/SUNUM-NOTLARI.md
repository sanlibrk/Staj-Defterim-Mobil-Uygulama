# Staj Defterim — sınıfta kelimesi kelimesine anlatım

**Süre:** 10–12 dakika. **Rota:** 1–4 / 5–8 / 9–13 / 14–17 / 18–21 / 22–26. Slayt 27–28, soru gelirse açılacak teknik kanıt ekleridir. Parantez içindeki ekran hareketlerini okumak yerine uygulayın. Örnek kullanıcı ve medya sentetiktir.

### Slayt 1–4 · Sorun ve arayüz | 00:00–01:40

Merhaba hocam. Ben Burak Şanlı. Staj Defterim’i anlatmaya tek bir soruyla başlamak istiyorum: Stajın son günü, iki hafta önce çektiğimiz bir fotoğrafın hangi işe ait olduğunu hatırlayabilir miyiz? Ben bu sorunu sonradan belgeyi daha hızlı yazmakla değil, bilgiyi oluştuğu anda tarihine ve bağlamına bağlamakla çözmeye çalıştım.

Uygulamada önce stajı açıyoruz, sonra kayda bir takvim günü veriyoruz. O günün işi, yöntemi, sonucu ve öğrendiklerimiz ayrı alanlarda kalıyor. Fotoğrafı da o kayda açıklamasıyla ekleyebiliyoruz. Buradaki ekran görüntüleri mağaza için üretilmiş örnek veriler. Bir öğrencinin gerçek staj defterini göstermiyorum.

İkinci ekranda taslağı görüyoruz. Taslak öğrenci yerine karar vermiyor. Yazdığım notları düzenliyor; içeriği görüp uygulamadan önce son söz bende. Belge hazır olunca iOS’un paylaşım arayüzünden Dosyalar’a ya da Word’e gönderebiliyorum. Önemli ayrım şu: Word’e gönderdiğim şey uygulamanın içindeki kaydın kendisi değil, o kayıttan oluşturulmuş ayrı bir dosya. Uygulama mağazaya da çıktı; fakat asıl anlatmak istediğim, bu sonucu mümkün kılan tasarım kararları.

### Slayt 5–8 · Sorumluluk ayrımı ve model | 01:40–03:15

Beşinci slaytta arayüz ile çekirdek arasındaki sınırı çizdim. SwiftUI, hangi ekranı göstereceğimle ilgileniyor. JournalModel ekran durumunu yönetiyor. JournalStore ve DOCXExporter ise arayüz katmanından bağımsız veri ve belge işi yapıyor. Çekirdek, klavyenin açık olup olmadığını ya da belgeyi hangi uygulamaya gönderdiğimi bilmek zorunda değil.

Şimdi altıncı slaytta save satırına dikkat edelim. Editöre staj listesinin tamamını vermedim. Editöre yalnızca çalıştıracağı kaydetme davranışını geçtim. Hangi stajın düzenlendiğini üst görünüm belirliyor. Bu küçük bir bağımlılık ayrımı. Ama tüm projede soyut depo protokolü var ya da eksiksiz Clean Architecture uyguladım demiyorum. Model bu sürümde somut JournalStore ile çalışıyor.

Yedinci slaytta arayüzdeki liste, depodan yeni sonuç geldikten sonra değişiyor. Yazma hatası fırlarsa atamanın sağ tarafı tamamlanmıyor; eski listeyi göstermeye devam edebiliyoruz. Sekizinci slayttaki LocalDate ise saat dilimini takvim gününden ayırıyor. Bir öğrenci gece geç saatte başka bir saat dilimine geçse de kayıt, anlattığı staj gününe ait kalmalı. Bu nedenle günü yıl, ay ve gün olarak ele aldım; sıralamayı da bu üç değerle yapıyorum.

### Slayt 9–13 · Kayıt hattı ve hata senaryosu | 03:15–05:20

Şimdi kullanıcı Kaydet’e dokunduğunda neler oluyor? Form, kaydı, yeni fotoğrafları ve ses verisini kaydetme davranışına gönderiyor. Başarı varsa editör kapanıyor. Bir hata olursa aynı formda kalıyoruz ve hata açıklamasını görüyoruz. Benim için bu önemliydi: Kullanıcı bir sorun çıktığında bütün yazdıklarını yeniden girmemeli.

Bir sonraki slaytta aynı güne ikinci kayıt kuralını görüyorsunuz. Başka kimlikli bir kayıt aynı tarihteyse depo bunu reddediyor. Ama aynı UUID’ye sahip eski kaydı düzenlemek ikinci kayıt sayılmıyor. Yani bu kuralın tek koruması arayüzdeki bir düğmenin açık veya kapalı olması değil; yazan katmanda da uygulanıyor.

On birinci slayt dosya sırasını gösteriyor. JSON metin ve medya kimlikleri için; JPEG ve ses dosyası ayrı. Yeni medyayı yazıyorum, sonra JSON’u atomik biçimde değiştiriyorum. Başarıdan sonra artık referans olmayan dosyaları temizliyorum. Yeni yazım hata verirse o sırada yazılmış yeni dosyalar geri alınmaya çalışılıyor. Burada atomik dediğim şey JSON’un değişimi. Toplam işlem birkaç fiziksel dosyadan oluştuğu için, veritabanındaki gibi her olası elektrik kesintisini kapsayan tek bir işlem garantisi vermiyorum.

Ses kaydı da dökümden ayrı. Desteklenen cihazda Türkçe tanımayı cihaz üzerinde istiyorum. Kullanıcı izin vermezse veya cihaz desteklemiyorsa çevrimiçi bir servise geçmiyorum; ses kalıyor ve öğrenci metni elle girebiliyor. Sonraki taslak da üretken yapay zekâ çağrısı değil. Notları ve varsa dökümü alanlara yerleştiriyor. Öğrenci sonucu görüp onaylıyor.

### Slayt 14–17 · Tek günlük Word dışa aktarma | 05:20–07:20

Word tarafı geliştirme sırasında en çok netleştirdiğim konu oldu. İlk sürüm tüm stajı veriyordu. Ama bazen öğretmen yalnız bir günün fotoğrafını ve açıklamasını istiyor. O gün için bütün arşivi paylaşmak gereksiz. Bu yüzden sıfırdan ikinci bir Word motoru yazmadım. Aynı üreticiye bir kapsam gönderdim.

On dördüncü slaytta entryID boşsa tüm staj, doluysa tek gün. Önce model depodan bir anlık görüntü alıyor. Daha sonra Word dosyası ayrı bir görevde hazırlanıyor. Şimdi on beşinci slayta bakalım. İlk yaptığım şey, seçilen günün UUID’sini bulmak ve listeyi tek güne indirmek. Fotoğrafları ancak bundan sonra okuyorum. Bunun somut sonucu şu: Salı gününün fotoğrafı eksikse, pazartesi gününün tek günlük Word dosyası yine de hazırlanabilmeli. Pazartesinin kendisi yoksa uygulama hata veriyor; yanlışlıkla bütün stajı paylaşmıyor.

DOCX, Word’de açılan bir ekran görüntüsü değil. Tarih, metin ve belge yapısı XML parçaları; fotoğraflar ayrı medya dosyaları. Aralarındaki ilişki belge paketinin içinde tanımlı. Bu parçalar ZIP kapsayıcısına konuyor. Dosya başarıyla oluşmadan paylaşma seçeneği görünmüyor. On yedinci slayttaki üç durum bu yüzden var: hazırlanıyor, hazır, hata. Hata ile başarılı sonuç aynı ekran davranışına düşmüyor.

### Slayt 18–21 · Klavye sorunu ve Apple incelemesi | 07:20–09:45

İlk seferde kısa formu gözden kaçırmıştım. Uzun bir form zaten kayabiliyor. Kısa formda ise klavyeyi aşağı çekme jestini taşıyacak kaydırma her zaman oluşmuyordu. Derleme 2’de Word doğru çıktı verdi ama kısa form kontrolü geçmedi. Onu Apple’a göndermedim.

Derleme 3’te çözüm yeni bir tutamaç eklemek değildi. Formun en yakın UIScrollView öğesini bulup klavye kapatmayı etkileşimli yaptım. Kısa içerikte de dikey esnemeyi açtım. Bir kod satırının değiştirdiği şey kayıt biçimi değil; parmak hareketinin kısa formda da doğal olarak klavyeye aktarılması.

Apple tarafında önemli bir ayrım var: Derleme 1 için Apple 2.1 kapsamında gerçek cihaz gösterimi ve yazılı açıklama istedi. TestFlight davetinin ulaştığı doğrulanmayınca mevcut mağaza paketini değiştirmek yerine ayrı bir geliştirme imzasıyla, kayıtlı iPhone’a proje kopyasını Windows üzerinden USB ile kurduk. Fiziksel kayıtta staj oluşturma, günlük, kamera, Türkçe döküm ve Word hazırlama gösterildi. İlk kayıtta özel bilgi görünüyordu; o kayıt iletilmedi. Düzenlenen özel çekim ve yedi maddelik cevap Apple’a eklendi. Bu kanıt Derleme 1’e ait; yeni klavye hareketinin veya tek gün seçiminin gerçek telefonda sınandığı anlamına gelmez.

Yerel Mac olmadığı için mağaza arşivini GitHub Actions’ın macOS çalıştırıcısında hazırladım. Arşivin hazırlanması, imzalanması, Apple’da işlenmesi ve incelemeye gönderilmesi ayrı aşamalardı. Yeni imzalı paket hazır ve seçilebilir olana kadar eski başvuru korundu; sonra 3 numaralı paket seçilerek gönderildi.

### Slayt 22–26 · Kanıt, tercih ve kapanış | 09:45–11:30

10 Aralık’ta Derleme 3 Apple tarafından onaylandı. App Store Connect’te Ready for Distribution ve bağlı paket numarası 3 göründü. Türkiye App Store sayfasının halka açık olduğunu da ayrı doğruladık. Android prototipi bunun parçası değil. Yeni iki değişiklik için kaynak ve simülatör kanıtı var; kapsamlı bir gerçek cihaz matrisi yaptığımı söylemiyorum.

Bu çalışmada en çok savunabileceğim karar, katmanları doğru noktalarda ayırmak oldu. ExportView paylaşılacak dosya hazır mı diye bakıyor. DOCXExporter Word yapısını oluşturuyor. Arşiv katmanı ZIP biçimini karşılıyor. Buna karşılık JournalStore bugün doğrulama ve kalıcı yazımı birlikte yönetiyor; proje büyürse orası ayrılabilir. JSON küçük veri ve çevrimdışı kullanım için pratikti. Çok büyük kayıtlar, sorgular veya cihazlar arası eşitleme gerekirse başka bir depolama çözümüne bakarım. Bu ihtiyaçlar yayındaki sürümün parçası değil.

(Gösteri mümkünse örnek stajı ve iki farklı dışa aktarma sonucunu açın. Telefon veya ağ uygun değilse 14–16. slaytlarda aynı farkı kod ve sentetik Word çıktısıyla gösterin.)

Son olarak şunu vurgulamak istiyorum: Projenin sonucu yalnızca “mağazaya bir uygulama koydum” değil. Bir günlük kaydının nereden nereye gittiğini, nerede hata verebildiğini ve hangi doğrulamanın hangi iddiayı desteklediğini gösterebiliyorum. Kaynak satırları, çalışma kaydı ve mağaza bağlantısı son slaytta. Teşekkür ederim.
