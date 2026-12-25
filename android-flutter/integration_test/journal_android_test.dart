import 'dart:io';

// Flutter 3.38+ compatibility while the newer SDK migrates this library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:staj_defteri/docx.dart';
import 'package:staj_defteri/journal.dart';
import 'package:staj_defteri/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android: staj, günlük, Word ve yeniden açma', (tester) async {
    final directory = await (await getApplicationSupportDirectory()).createTemp(
      'staj-android-smoke-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final journal = Journal(directory);
    await journal.open();
    await tester.pumpWidget(StajApp(journal: journal));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Staj ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Ad soyad'),
      'Ada Örnek',
    );
    await tester.ensureVisible(find.widgetWithText(TextField, 'Staj yeri'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Staj yeri'),
      'Örnek Atölye',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await journal.idle;
    await tester.pumpAndSettle();
    expect(find.text('Örnek Atölye'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Örnek Atölye'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Günlük kayıt ekle').hitTestable(), 100);
    await tester.tap(find.text('Günlük kayıt ekle'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('journal-field-0')),
      100,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(
      find.byKey(const ValueKey('journal-field-0')),
      'Birlikte test yaptık.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await journal.idle;
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Word belgesi oluştur').hitTestable(), -100);
    await tester.tap(find.text('Word belgesi oluştur'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('Word belgesi hazır'), findsOneWidget);
    expect(find.text('Paylaş veya kaydet'), findsOneWidget);
    final temporary = await getTemporaryDirectory();
    final exports = Directory('${temporary.path}/StajDefteriExports');
    expect(
      exports.listSync(recursive: true).any((x) => x.path.endsWith(docxName)),
      isTrue,
    );
    await tester.tap(find.text('Bitti'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tek gün seç').hitTestable(), 100);
    await tester.tap(find.text('Tek gün seç'));
    await tester.pumpAndSettle();
    expect(find.text('Tek günü Word’e aktar'), findsOneWidget);
    final chosen = dayLabel(journal.records.single.entries.single.date);
    await tester.tap(find.text(chosen));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('Word belgesi hazır'), findsOneWidget);
    expect(exports.listSync(recursive: true).any((x) => x.path.endsWith('Staj Defteri - ${journal.records.single.entries.single.date}.docx')), isTrue);
    final reopened = Journal(directory);
    await reopened.open();
    expect(reopened.records.single.studentName, 'Ada Örnek');
    expect(
      reopened.records.single.entries.single.work,
      'Birlikte test yaptık.',
    );
  });
}
