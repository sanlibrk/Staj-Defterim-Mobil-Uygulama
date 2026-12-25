import 'dart:io';

// Flutter 3.38+ compatibility while the newer SDK migrates this library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staj_defteri/main.dart';
import 'package:staj_defteri/journal.dart';

void main() {
  testWidgets('staj ekle, günlük yaz, aç ve değişiklikten vazgeç', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('staj-flow');
    addTearDown(() => dir.deleteSync(recursive: true));
    final journal = Journal(dir);
    await tester.runAsync(journal.open);
    await tester.pumpWidget(StajApp(journal: journal));
    await tester.pumpAndSettle();
    expect(find.text('Henüz staj yok'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Staj ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Ad soyad'),
      'Ada Öğrenci',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Staj yeri'),
      'Örnek Kurum',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Kaydet'));
      await journal.idle;
    });
    await tester.pumpAndSettle();
    expect(journal.records.map((i) => i.workplace), ['Örnek Kurum']);
    expect(
      find.text('Yeni staj'),
      findsNothing,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .toList()
          .join(' | '),
    );
    await tester.tap(find.widgetWithText(ListTile, 'Örnek Kurum'));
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
      'Bugün test yaptım.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Kaydet'));
      await journal.idle;
    });
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bugün test yaptım.'), 100);
    await tester.tap(find.text('Bugün test yaptım.'));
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
      'Geçici değişiklik',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Değişiklikleri sil'));
    await tester.pumpAndSettle();
    expect(journal.records.single.entries.single.work, 'Bugün test yaptım.');
  });
}
