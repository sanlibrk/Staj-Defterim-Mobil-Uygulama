# Staj Defterim — 15 slaytlık sınıf anlatımı

**Süre:** 10–12 dakika. **Örnek veri:** sentetik, ilk adayın gerçek simülatör ekranları; Build 3 özellikleri sabit kaynak revizyonuyla doğrulandı.

## 01 · Staj Defterim

Merhaba hocam, staj sırasında oluşan bilgiyi o günün bağlamında saklamak ve düzenlenebilir belgeye dönüştürmek için tasarladığım iOS uygulamasını anlatacağım. Mağazaya çıkan sürüm 1.0 (3); ekrandaki sentetik kayıt önceki adayın gerçek simülatör görüntüsüdür.

*Kanıt:* README; YAYIN-DURUMU; ilk aday ekran kanıtı.

## 02 · Bir stajın dijital akışı

Gerçek uygulama kayıtların stajlara göre ayrıldığı bir listeyle açılıyor. Staj detayına girince başlangıç ve bitiş tarihleri, öğrenci ve kurum bilgileri ile o stajın günlükleri geliyor. Build 3, tek gün seçimli Word dışa aktarımını ekledi; eski galeriyi yeni arayüz gibi göstermiyorum.

*Kanıt:* JournalViews.swift; README; b28de7c.

## 03 · Günlük formu ve onaylı taslak

Günlükteki iş, yöntem, sonuç ve öğrenilenler ayrı alanlardır. JournalDraft aynı alanlardaki notları birleştirir; ses dökümü iş alanına eklenebilir. Kullanıcı taslağı onaylamadan metin asıl günlükte değişmez.

*Kanıt:* Sources/StajDefteriCore/Models.swift; JournalAudio.swift.

## 04 · Fotoğraf ve ses: çevrim dışı medya

İzin verilmezse alternatif kullanıcı akışı korunur. Fotoğraf ve ses verisinin JSON içine gömülmemesinin nedeni büyük ikili verileri ayrı dosyalarda yönetmek. Türkçe tanıma her telefonda zorunlu olarak bulunmaz; destek ve izin varsa cihaz içi tanıma kullanılır.

*Kanıt:* Sources/StajDefteriApp/PhotoPicker.swift; JournalAudio.swift; Store.swift.

## 05 · Word belgesi: tek gün veya tüm staj

Tek günlük belge bütün stajın paylaşılmasını önler. Tüm stajda kapak ve gün başlangıcı korunur. Word dosyasında metin düzenlenebilir, resim ve açıklama beraber gelir. Ham ses belgeye eklenmez; onaylanmış döküm günlük metnindeyse aktarılır.

*Kanıt:* ExportView.swift; DOCXExporter.swift; DOCX örneği.

## 06 · SwiftUI’dan depoya: sorumluluk ayrımı

Arayüz olay toplar ama disk formatını bilmez. JournalModel ana aktörde UI durumunu ve async işler akışını yönetir; JournalStore actor yazımı sıralar. Belge üreticisi çıkış formatından sorumludur. Bu pratik sorumluluk ayrımıdır, her bağımlılığın protokolle soyutlanmış olduğu iddiası değil.

*Kanıt:* Build 3 Sources/StajDefteriApp ve Core.

## 07 · Depo düzeni ve teknoloji haritası

Kodun tamamını aynı klasöre koymak yerine ekran, iş mantığı, kaynak ve testleri ayırdım. App Store’a giden iOS kodunu b28de7c revizyonunda sabitliyorum; ana dalın tek başına ses ve tek günlük aktarım özelliklerinin tümünü içerdiğini iddia etmiyorum.

*Kanıt:* Build 3 source tree; GELISTIRME-DALLARI.

## 08 · Kayıt modeli ve tarih kuralları

Internship ve JournalEntry modelleri Codable ve Sendable. Tarih YYYY-AA-GG biçiminde kodlanır ve yerel gösterim takvim tarihini kaydırmaz. Aynı stajda duplicateEntryDate kuralı depoda uygulanır; böylece arayüz dışından da korunur.

*Kanıt:* Sources/StajDefteriCore/Models.swift; JournalStore.swift.

## 09 · Kalıcı yazma ve hata geri dönüşü

Yeni veriyi yazdıktan sonra eski kayıt indeksini atomik değiştirmek eski dosyaları erken silme riskini azaltır. Atomik çok dosyalı veritabanı işlemi garanti etmez. Başarısız işlemde uygulama yazılmış yeni medyayı kaldırmayı dener; açılışta referansı kalmamış dosyaları da denetler.

*Kanıt:* JournalStore.commit / load; JournalModel / EntryEditor.

## 10 · Kayıt ekranı ve klavye düzeltmesi

Staj ve günlük seçimini üst görünüm yönetir, editör dışarıdan gelen kaydetme davranışını çalıştırır. İlk tek günlük Word adayı olan Build 2 klavye kabul testini geçmedi; kısa formda bile doğal aşağı kaydırma için scroll view etkileşimli kapatma ve bounce ayarı yapıldı.

*Kanıt:* PR #6; Build3 JournalEditors.swift; iOS CI.

## 11 · Tek günlük DOCX: filtrele, üret, paylaş

Kapsam filtreleme fotoğraflar okunmadan yapılır. Tek günlük seçimde olmayan UUID için hata oluşur; tüm staj seçimi kendiliğinden açılmaz. DOCXExporter belge parçalarını ve ilişkileri üretir, DOCXArchive ZIP kapsayıcısını oluşturur. Dosya bitmeden paylaşım başlamaz.

*Kanıt:* Build3 exportSnapshot, JournalModel.export, DOCXExporter.

## 12 · Test kapsamı: hangi iddia doğrulandı?

Temel 7 testin geçtiği ilk kaynak kanıtı ile sonraki Build 3 simülatör kapsamını ayrı tutuyorum. Word’ün gerçek masaüstü uygulamasında düzenlenebildiği kontrol edildi. Fiziksel iPhone 16 videosu yalnız Build 1’in temel akışını kanıtlar; bütün cihaz kombinasyonlarını değil.

*Kanıt:* README; CI 48418018320; yayın günlüğü.

## 13 · Mac olmadan iOS paketinin yayın hattı

Yerel Mac olmadığı için GitHub macOS çalıştırıcısı Xcode arşivini oluşturdu. Arşiv, dağıtım imzası, Apple yüklemesi ve incelemesi ayrı adımlar. Gerçek cihaz kurulumu ayrı geliştirme imzasıyla Windows USB üzerinden yapıldı. Gizli sertifika ve aygıt bilgileri sunumda paylaşılmaz.

*Kanıt:* docs/ders/YAYIN-DURUMU.md; PROJE-SURECI.md.

## 14 · İlk başvurudan Build 3 onayına

Apple’ın ilk isteği 2.1 kapsamında ürün davranışının gerçek cihazda gösterilmesiydi; ilk aday onaylanmadı. Build 2 klavye nedeniyle incelemeye verilmedi. 10 Aralık Build 3 onaylanarak dağıtıma hazır oldu; Türkiye’de ürün sayfası ayrıca görüldü. Bu, indirme ve kesin yayın saati istatistiği değildir.

*Kanıt:* docs/ders/YAYIN-DURUMU.md; App Store.

## 15 · Teknik tercihler, sınırlar ve kaynaklar

Sonuç olarak yalnız çalışan bir ürün değil; verinin ekran, çekirdek, yerel dosyalar ve düzenlenebilir belge boyunca nasıl ilerlediğini açıklayabiliyorum. Gösterimde örnek bir kaydı düzenleyip tek gün ve tüm staj dosyalarını karşılaştıracağım. Kaynak kod, PR, CI ve mağaza sayfası burada. Teşekkür ederim.

*Kanıt:* README; PR #6; CI; App Store; yayın günlüğü.

