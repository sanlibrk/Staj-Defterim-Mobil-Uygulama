# Staj Defterim · 26 slayt için konuşmacı notları

**10–12 dakikalık rota:** 1 → 3–4 → 5–6 → 9–11 → 14–16 → 18–19 → 21–23 → 25. Sorular için diğer slaytları açın.

## 1–4 · Kullanıcıya ne sağlıyor?
- Stajın sonunda notları ve fotoğrafları yeniden birleştirmek yerine, kayıt oluştuğu gün saklanır. Uygulama notları tarih, iş, yöntem, sonuç ve öğrenilenler olarak düzenler.
- Mağazadan alınan ekranlar örnek içeriktir. Günlük düzenleme ve Word paylaşımı gösterilir. Yeni sürümdeki tek gün seçiminin davranışını canlı demoda ya da 14–15. slayttaki kodda gösterin.

## 5–13 · Arayüzden kayda
- 5–7: SwiftUI, Form ve Sheet işini üstlenir. Closure ile üst görünümde hangi stajın düzenlendiği bağlanır. `@MainActor` ve `@Observable` modeli, bir `JournalStore` aktöründen dönen son listeyi gösterir. Bir ekranı test etmek için kaydetme davranışı değiştirilebilir; bütün sistemde soyut depo protokolü yoktur.
- 8–10: `LocalDate` takvim günüdür. Yeni UUID aynı tarihte zaten varsa kayıt reddedilir; UUID aynıysa düzenleme mümkündür. Kurallar depoda, kullanıcıya gösterilen hata editörde kalır.
- 11: Yeni medya UUID’leri, gelen ikili veri ve önceki medya birlikte doğrulanır. Yeni medya önce, sonra JSON atomik şekilde yazılır. Hata halinde yeni dosyalar kaldırılır; eski medya ancak başarılı kayıttan sonra temizlenir. Bu birden fazla dosyayı kapsayan tek veritabanı işlemi değildir.
- 12–13: Ses kaydı isteğe bağlıdır. Türkçe döküm varsa cihaz içidir; izinsiz veya destek yoksa kayıt kalır ve kullanıcı elle yazabilir. Taslak kuralları metni düzenler; olgu icat eden bir üretken model kullanılmaz. Belgeye ses dosyası gömülmez.

## 14–17 · Word üretiminin neden iki yolu yok?
- `entryID == nil` tüm stajdır; değer varsa yalnızca seçili kaydın fotoğrafları okunur. Başka günün eksik fotoğrafı tek günlük dışa aktarımı durdurmamalıdır.
- Aynı `DOCXExporter` iki biçimi de üretir. Tek gün için tam bir gün gerekir. Belge, WordprocessingML parçaları ve medya olarak ZIP’e yazılır; geçici dosya tamamlanmadan paylaşım URL’si dönmez.
- Belge bağımsızdır: Word’de düzenleme uygulama kaydını değiştirmez. Ekran hazırlama, başarı ve hatayı ayrı gösterir.

## 18–22 · Revizyon, inceleme ve yayın
- 1.0 (1): Apple 2.1 kapsamında fiziksel iPhone gösterimi ve ek bilgi istedi. Ayrı geliştirme imzası kullanıldı; Windows’ta USB üzerinden kayıtlı iPhone’a kuruldu. Örnek akış kaydedildi, kişisel veri içeren ilk çekim gönderilmedi. Düzeltilmiş video ve yedi maddelik yanıt App Review’a yüklendi. Bu kanıt Build 1’e aittir.
- 1.0 (2): Günlük Word kapsamı doğrulandı ama kısa formun klavye kaydırması sorunluydu. Apple incelemesine verilmedi.
- 1.0 (3): Formun doğal iOS kaydırma davranışı kısa içeriğe de taşındı. Yeni tutamaç eklenmedi. GitHub Actions üzerindeki macOS iOS kontrolleri iki Word seçeneğini ve kısa/uzun klavye akışını doğruladı. Eski başvuru yeni imzalı paket hazır ve seçilebilir olunca çekildi; yalnız 3 gönderildi.
- Bir derlemenin Apple’a yüklenmesi, işlenmesi, incelemeye girmesi ve mağazada görünmesi ayrı aşamalardır. 10 Aralık 2026’da Türkiye App Store’da 1.0 (3) halka açık doğrulandı. Çin ana karası hariç 174 bölge seçildi; her bölgenin indirilebilirliği ayrı doğrulanmış değildir. Android prototipi Google Play’e gönderilmedi.

## 23–26 · Sorular, demo ve sınırlar
- **SRP / SoC örneği:** Paylaşım durumunu ExportView; Word içeriğini DOCXExporter; ZIP ayrıntısını DOCXArchive yönetir. JournalStore bugün doğrulama ve depolama yaşam döngüsünü birlikte taşır. Tam SOLID veya Clean Architecture uygulaması iddiasında bulunmayın.
- **Depoda neden actor?** Aynı aktördeki yazma akışları üst üste binmez. Bu, birden fazla dosyada mutlak çökme güvenliği anlamına gelmez.
- **Neden JSON, ne zaman değiştirirsin?** Hesapsız çevrimdışı ve küçük veri için az bağımlılık. Daha büyük veri, sorgu veya çok cihazlı senkronizasyon gerekirse SQLite/migrasyon değerlendirilebilir; bu sürümde yok.
- **Demo:** Örnek iki günlük staj açın. İlk gün notunu kaydedin; tek gün ile tüm stajı Word’de karşılaştırın. Ardından 14 ve 15. slaytlarda `export` ve `exportSnapshot` fonksiyonlarını açın.
