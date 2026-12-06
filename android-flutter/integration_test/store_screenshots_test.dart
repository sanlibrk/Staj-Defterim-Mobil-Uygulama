// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:staj_defteri/journal.dart';
import 'package:staj_defteri/main.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture real Staj Defteri screens with fictional data', (
    tester,
  ) async {
    final dir = await (await getApplicationSupportDirectory()).createTemp(
      'store-screenshots-',
    );
    addTearDown(() => dir.delete(recursive: true));
    final journal = Journal(dir);
    await journal.open();
    final record = Internship(
      studentName: 'Ada Örnek',
      school: 'Örnek Üniversitesi',
      department: 'Bilgisayar Mühendisliği',
      workplace: 'Örnek Atölye',
      startDate: '2026-07-01',
      endDate: '2026-07-30',
    );
    await journal.saveInternship(record);
    final graphic = img.Image(width: 500, height: 250);
    img.fill(graphic, color: img.ColorRgb8(21, 63, 99));
    img.drawRect(
      graphic,
      x1: 45,
      y1: 35,
      x2: 455,
      y2: 215,
      color: img.ColorRgb8(175, 208, 240),
      thickness: 3,
    );
    img.drawString(
      graphic,
      'ORNEK TEST CIZIMI',
      font: img.arial48,
      x: 63,
      y: 95,
      color: img.ColorRgb8(255, 255, 255),
    );
    final photo = JournalPhoto(
      caption: 'Sentetik test şeması: örnek doğrulama akışı.',
    );
    final entry = JournalEntry(
      date: '2026-07-03',
      shortNotes: 'Doğrulama ekranını üç örnek girişle kontrol ettim.',
      dictation: 'Boş değer ve geçerli giriş sonuçlarını ayrı ayrı kaydettim.',
      work: 'Doğrulama ekranını test ettim.',
      method: 'Örnek kayıtlar kullanarak alanları denedim.',
      result: 'Geçerli ve eksik bilgiler doğru ayrıldı.',
      learning:
          'Hata mesajını giriş alanına yakın göstermek gezinmeyi kolaylaştırıyor.',
      photos: [photo],
    );
    await journal.saveEntry(record.id, entry, {
      photo.id: img.encodeJpg(graphic),
    });
    await journal.saveEntry(
      record.id,
      JournalEntry(date: '2026-07-02', work: 'Deneme ortamını hazırladım.'),
      {},
    );
    await tester.pumpWidget(StajApp(journal: journal));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    Future<void> capture(String name) async {
      await tester.pumpAndSettle(const Duration(milliseconds: 150));
      await binding.takeScreenshot(name);
    }

    await capture('01-stajlar');
    await tester.tap(find.widgetWithText(ListTile, 'Örnek Atölye'));
    await capture('02-staj-bilgileri');
    final row = find.text('Doğrulama ekranını test ettim.');
    await tester.scrollUntilVisible(row, 160);
    await tester.tap(row);
    await capture('03-gunluk-editoru');
    final create = find.text('Günlük taslağı oluştur');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await capture('04-gunluk-taslagi');
    await tester.tap(find.text('Vazgeç').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Word belgesi oluştur'), -100);
    await tester.tap(find.text('Word belgesi oluştur'));
    await capture('05-word-hazir');
    expect(find.text('Word belgesi hazır'), findsOneWidget);
  });
}
