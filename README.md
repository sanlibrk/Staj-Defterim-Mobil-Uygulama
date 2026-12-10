# Staj Defterim

**Günlük not ve Word raporu · iPhone ve iPad**

Staj günlerini tek yerde takip edin. Kısa notlarınızı, açıklamalı fotoğraflarınızı ve ses kayıtlarınızı ekleyin; stajın tamamını tarih sıralı, düzenlenebilir bir Word belgesine dönüştürün.

**App Store’a gönderilen iOS sürümü:** **1.0 (3)** · iOS/iPadOS 17+ · Türkçe · Ücretsiz, reklamsız, hesap gerektirmez. **10 Aralık 2026’da son doğrulanan durum:** Apple incelemesi bekleniyor; onay sonrası elle yayın seçili. Mağaza yayını doğrulanmadı. [Yayın günlüğü](docs/ders/YAYIN-DURUMU.md) · [Tek günlük DOCX ve klavye değişiklikleri (PR #6)](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/pull/6)

## Bu sürümde neler var?

- **Staj ve günlük:** Öğrenci, okul, staj yeri ve tarih bilgilerini kaydedin. Her gün için *Ne yaptım*, *Nasıl yaptım*, *Sonuç* ve *Öğrendiklerim* alanlarını doldurun. Kayıtları yeniden açabilir, düzenleyebilir veya silebilirsiniz.
- **Açıklamalı fotoğraflar:** Albümden fotoğraf seçin veya kamerayla çekin; her fotoğrafa ayrı açıklama ekleyin.
- **Sesli not ve Türkçe döküm:** Ses kaydedip dinleyin. Cihazınız Türkçe çevrim dışı konuşma tanımayı destekliyorsa kayıtlı sesli notu yazıya çevirip düzenleyin. Bu destek yoksa kaydı dinleyebilir ve metni elle yazabilirsiniz; uygulama sesi çevrim içi bir tanıma hizmetine göndermez.
- **Düzenlenebilir günlük taslağı:** Kısa notlarınızı ve ses dökümünü önizleyip kontrol edin. Değişiklikler yalnızca siz onayladığınızda günlüğe uygulanır.
- **Word’e aktarım:** **Word’e aktar** ile bir kaydedilmiş günü veya tüm stajı düzenlenebilir DOCX’e dönüştürün. Tek günlük belgede diğer günler yer almaz; toplu belgenin kapağı ve her günlük için yeni sayfa korunur. Kaydedilen metin, fotoğraflar ve açıklamalar aktarılır; ham ses dosyaları eklenmez. Belge, okulunuzun zorunlu şablonunun yerine geçmez.

Staj kayıtları cihazda işlenir ve saklanır. Oluşturduğunuz Word dosyasını kaydetmek veya paylaşmak istediğiniz yeri siz seçersiniz.

## Sürüm ekranları ve örnek çıktı

[iPhone ve iPad ekran görüntüleri](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/runs/47722447698#artifacts), incelemeye gönderilen iOS 1.0 (1) kaynak revizyonundan GitHub Actions ile üretildi. Bunlar sentetik verili simülatör çekimleridir. GitHub arşivlerinin erişimi süreyle sınırlıdır; App Store Connect’e yüklenen görsellerle birebir aynı oldukları ayrıca doğrulanmadı.

<img src="docs/media/docx-preview.png" alt="Word'de açılan örnek DOCX'in tarihli günlük sayfası, çalışma alanları ve açıklamalı görseli" width="500">

*Sentetik test verisiyle oluşturulan örnek Word çıktısı. Bu görsel mağaza ekran görüntüsü değildir.*

## Mobil Uygulama Geliştirme dersi: proje raporu ve sunum

Proje, staj boyunca dağınık kalan günlük notları ve fotoğrafları, öğrencinin son söz sahibi olduğu düzenlenebilir bir Word raporuna dönüştürmek için geliştirildi. Bu çalışma problem tanımını, çevrimdışı veri modelini, günlük taslağı ile DOCX çıktısını ve iOS sürümünün GitHub Actions’tan App Store Connect’e uzanan yolunu belgeliyor. İlk başvurunun ardından Apple’ın istediği fiziksel cihaz kanıtı, Windows’tan kurulum ve ikinci başvuru ayrıca vaka incelemesi olarak anlatıldı.

- [Ayrıntılı proje raporu (PDF)](docs/ders/Staj-Defterim-Proje-Raporu.pdf) · [GitHub’da okunabilir metin](docs/ders/Staj-Defterim-Proje-Raporu.md)
- [Güncel ders sunumu (46 slayt, PDF)](docs/ders/Staj-Defterim-Ders-Sunumu.pdf) · [Etkileşimli sunum (HTML, indirip tarayıcıda açın)](docs/ders/Staj-Defterim-Etkilesimli-Sunum.html) · [Konuşmacı notları](docs/ders/SUNUM-NOTLARI.md) · [Düzenlenebilir sunum kaynağı](docs/ders/Staj-Defterim-Sunum-Kaynagi.zip)
- [Düzenlenebilir proje raporu (Word)](docs/ders/Staj-Defterim-Proje-Raporu.docx)
- [Fikirden yeniden incelemeye: geliştirme ve yayın vaka incelemesi](docs/ders/PROJE-SURECI.md)
- **[Yayın günlüğü](docs/ders/YAYIN-DURUMU.md):** Derleme 1, Apple’ın 2.1 isteğine fiziksel iPhone kaydı ve yedi maddelik yanıtla yeniden gönderildi. Sonrasında Derleme 3, tek günlük Word ve klavye düzeltmeleriyle 1’in yerini aldı. Son durum **1.0 (3) · Waiting for Review**. Derleme 2 incelemeye gönderilmedi.

## Geliştirme kaynakları

[Kaynak dalları, Android ve planlanan güncellemeler](docs/GELISTIRME-DALLARI.md) ayrı belgelenir; bunlar App Store iOS 1.0 (1) özellik listesi değildir.

## Mimari

- **iOS uygulaması.** SwiftUI staj ve günlük ekranlarını, UIKit ve AVFoundation kamera akışını, PhotosPicker ise seçilen fotoğrafların içe aktarımını yönetir. Belge, iOS paylaşım ekranından kullanıcının seçtiği konuma veya uygulamaya gönderilir. [1.0 (1) uygulama kaynakları](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/tree/62f198ba89361599acd4242709a474398238d809/Sources/StajDefteriApp)
- **Yerel veri bütünlüğü.** Foundation tabanlı Swift paketindeki `JournalStore` actor'ı okuma ve yazmaları sıraya alır. Uygulamanın özel alanında sürümlü bir JSON dosyası ve ayrı JPEG dosyaları saklanır. Yeni fotoğraflar yazıldıktan sonra JSON atomik olarak değiştirilir. Başarısız yazımda önceki kayıt korunur, kullanım dışı kalan fotoğraflar başarılı işlemden sonra temizlenir. Günlük tarihleri saat dilimi değişse de aynı takvim gününü temsil eder. [Veri katmanı](Sources/StajDefteriCore/JournalStore.swift) · [Veri modelleri](Sources/StajDefteriCore/Models.swift)
- **DOCX üretimi.** Dışa aktarım, güncel kayıtlar ve onlara bağlı fotoğrafların birlikte okunmasıyla başlar. Üretici, öğrencinin metnini düzenlenebilir WordprocessingML paragraflarına yerleştirir, JPEG dosyalarını pakete gömer ve her günlük başlığına sayfa başlangıcı kuralı uygular. DOCX yerel olarak oluşturulur ve üçüncü taraf kütüphane gerektirmez. [DOCX üreticisi](Sources/StajDefteriCore/DOCXExporter.swift)

## Doğrulama

| Kapsam | Sonuç |
| --- | --- |
| Swift temel paket testleri | Linux ve GitHub'ın macOS çalıştırıcısında **7/7 geçti**. Kayıtları yeniden açma, düzenleme, silme, yazma hatasından sonra tekrar deneme, takvim tarihi, DOCX yapısı ve güncel kayıtlardan dışa aktarım sınandı. |
| Microsoft Word | Swift'in ürettiği örnek DOCX Windows'ta Word ile açıldı. Kapak ve iki günlük üç sayfada görüntülendi. Gömülü fotoğraflar ve açıklamalar incelendi. Günlük metni düzenlendi ve yeniden açıldığında değişikliğin korunduğu doğrulandı. |
| iOS arşiv derlemesi | Xcode ile imzasız iOS Release arşivi oluşturuldu. Arşivdeki uygulama bilgileri ve varlık kataloğu kontrol edildi. |
| Fiziksel iPhone 16, iOS 1.0 (1) kaynak adayı | Uygulama açılışı, tarihli günlük, kamera, Türkçe ses notu dökümü, taslak ve Word belgesi üretimi gerçek aygıtta gösterildi. Tüm cihazlar ve izin kombinasyonları doğrulanmış değildir. |
| iPhone simülatörü | iPhone 17 simülatöründe Debug derlemesi kuruldu, başlatıldı ve açılışın ardından çalıştığı doğrulandı. Genişletilmiş cihaz kontrol listesi aşağıdadır. |

[Swift testleri](Tests/StajDefteriCoreTests) · [iOS CI sonuçları](https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama/actions/workflows/ios.yml)

## Yerelde çalıştırma

Aşağıdaki komutlar iOS 1.0 (1) kaynak adayını açar. Android için [geliştirme belgelerine](docs/GELISTIRME-DALLARI.md) bakın.

iOS uygulamasını çalıştırmak için macOS üzerinde Xcode 15 veya üzeri gerekir.

```sh
git clone https://github.com/sanlibrk/Staj-Defterim-Mobil-Uygulama.git
cd Staj-Defterim-Mobil-Uygulama
git switch --detach 62f198ba89361599acd4242709a474398238d809
open StajDefteri.xcodeproj
```

Xcode'da **StajDefteri** şemasını ve iOS 17 veya üzeri bir iPhone ya da iPad simülatörünü seçin. Gerçek cihaz için **Signing & Capabilities** altında geliştirme ekibinizi belirleyin. Kamera çekimini gerçek cihazda deneyin.

Platformdan bağımsız çekirdek testlerini depo kökünden çalıştırın.

```sh
swift test
```

## Sürüm öncesi cihaz kontrolü

- [ ] Uçak modunda bir staj ve iki farklı tarihte günlük oluşturun. Dört metin alanını doldurun, fotoğraf ve açıklama ekleyin. Uygulamayı tamamen kapatıp açtıktan sonra kayıtları yeniden açın.
- [ ] Bir günlük ve fotoğraf açıklamasını düzenleyin. Bir fotoğrafı, bir günlüğü ve ayrı bir deneme stajını silin. Uygulamayı yeniden açıp değişikliklerin korunduğunu kontrol edin.
- [ ] Fotoğraf seçicide birden çok görsel seçin ve ayrı bir denemede seçimi iptal edin. Eklerin seçiminizle eşleştiğini doğrulayın.
- [ ] Gerçek iPhone'da ilk kamera isteğini reddedin. Günlük kaydının ve fotoğraf seçicinin kullanılabildiğini kontrol edin. Ardından Ayarlar'dan izin verip bir fotoğraf çekin ve günlüğe kaydedin.
- [ ] İki günlük içeren bir DOCX'i iOS paylaşım ekranından Dosyalar'a kaydedin. Word'de tarihlerin yeni sayfalardan başladığını, görsellerin ve açıklamaların doğru güne ait olduğunu ve metnin düzenlenip yeniden kaydedilebildiğini kontrol edin.
- [ ] iPad'de dikey ve yatay görünümü, desteklenen iOS sürümlerinde temel akışları, büyük metin boyutunu ve VoiceOver'ı kontrol edin.

## English summary

Staj Defterim 1.0 (1) is the Turkish-language iOS/iPadOS 17+ build submitted for App Review. It is an offline internship journal with captioned photos, local voice notes, on-device Turkish transcription on compatible devices, and editable Word export for the entire internship. Public App Store availability has not been verified.
