import 'dart:io';

import 'package:flutter/services.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staj_defteri/daily_draft.dart';
import 'package:staj_defteri/journal.dart';
import 'package:staj_defteri/main.dart';
import 'package:staj_defteri/recovery.dart';
import 'package:staj_defteri/voice.dart';

void main() {
  test(
    'daily draft preserves existing prose and keeps captions with photos',
    () {
      final draft = DailyDraft.fromNotes(
        existingWork: 'Mevcut paragraf.',
        shortNotes: 'İki test yaptım.',
        dictation: 'Sonucu ekiple kontrol ettim.',
        photoCaptions: ['   ', ' Deneme fotoğrafı '],
      );
      expect(draft.work, contains('Mevcut paragraf.'));
      expect(draft.work, contains('Kısa notlar\nİki test yaptım.'));
      expect(
        draft.work,
        contains('Konuşma dökümü\nSonucu ekiple kontrol ettim.'),
      );
      expect(draft.work, isNot(contains('Deneme fotoğrafı')));
      expect(draft.photoCaptions, ['Deneme fotoğrafı']);
      final repeat = DailyDraft.fromNotes(
        existingWork: draft.work,
        shortNotes: 'İki test yaptım.',
        dictation: 'Sonucu ekiple kontrol ettim.',
        photoCaptions: [],
      );
      expect(repeat.work, draft.work);
    },
  );

  test('legacy journal has empty optional speech and audio fields', () {
    final old = JournalEntry().toJson()
      ..remove('audio')
      ..remove('shortNotes')
      ..remove('dictation');
    final entry = JournalEntry.fromJson(old);
    expect(entry.shortNotes, '');
    expect(entry.dictation, '');
    expect(entry.audio, isEmpty);
  });

  test(
    'voice attachments recover as drafts, persist, reopen and delete transactionally',
    () async {
      final directory = await Directory.systemTemp.createTemp('staj-voice-');
      addTearDown(() => directory.delete(recursive: true));
      final journal = Journal(directory);
      await journal.open();
      final internship = Internship(studentName: 'Ada', workplace: 'Örnek');
      await journal.saveInternship(internship);
      final record = JournalAudio(durationMs: 1450);
      final fake = await File(
        '${directory.path}/fixture.m4a',
      ).writeAsBytes(List.generate(32, (i) => i));
      final entry = JournalEntry(
        shortNotes: 'İlk test',
        dictation: 'Verileri kontrol ettim.',
        audio: [record],
      );

      final recovery = DraftRecovery(journal);
      await recovery.write(
        EditorDraft(
          internship.id,
          entry,
          true,
          {},
          audioFiles: {record.id: fake},
        ),
      );
      final draft = (await recovery.read())!;
      expect(draft.entry.dictation, 'Verileri kontrol ettim.');
      expect(
        await draft.audioFiles[record.id]!.readAsBytes(),
        await fake.readAsBytes(),
      );
      expect(journal.records.single.entries, isEmpty);

      await journal.saveEntry(
        internship.id,
        draft.entry,
        {},
        audioFiles: draft.audioFiles,
      );
      expect(
        await journal.audioFile(record.id).readAsBytes(),
        await fake.readAsBytes(),
      );
      await recovery.clear();
      final other = Journal(directory);
      await other.open();
      final saved = other.records.single.entries.single;
      expect(saved.audio.single.durationMs, 1450);
      expect(saved.shortNotes, 'İlk test');
      await other.deleteEntry(internship.id, entry.id);
      expect(await other.audioFile(record.id).exists(), isFalse);
    },
  );

  testWidgets(
    'offline dictionary fallback leaves typing available and draft application explicit',
    (tester) async {
      final directory = Directory.systemTemp.createTempSync(
        'staj-dictation-ui-',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final journal = Journal(directory);
      await tester.runAsync(journal.open);
      final record = Internship(studentName: 'Ada', workplace: 'Örnek');
      await tester.runAsync(() => journal.saveInternship(record));
      final testMessenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      testMessenger.setMockMethodCallHandler(VoiceBridge.channel, (call) async {
        if (call.method == 'startDictation') {
          throw PlatformException(
            code: 'dictation_unavailable',
            message: 'Cihazda çevrim dışı Türkçe tanıma yok.',
          );
        }
        return null;
      });
      addTearDown(
        () => testMessenger.setMockMethodCallHandler(VoiceBridge.channel, null),
      );
      await tester.pumpWidget(StajApp(journal: journal));
      await tester.tap(find.widgetWithText(ListTile, 'Örnek'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Günlük kayıt ekle'), 100);
      await tester.tap(find.text('Günlük kayıt ekle'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Konuş ve yaz (çevrim dışı)'));
      await tester.tap(find.text('Konuş ve yaz (çevrim dışı)'));
      await tester.pumpAndSettle();
      expect(
        find.text('Cihazda çevrim dışı Türkçe tanıma yok.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Kısa notlar'),
        'Dosyaları tek tek inceledim.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Günlük taslağı oluştur'));
      await tester.tap(find.text('Günlük taslağı oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Günlük taslağını incele'), findsOneWidget);
      expect(journal.records.single.entries, isEmpty);
      await tester.tap(find.text('Ne yaptım alanına uygula'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Kaydet'));
        await journal.idle;
      });
      await tester.pumpAndSettle();
      expect(
        journal.records.single.entries.single.work,
        contains('Dosyaları tek tek inceledim.'),
      );
      expect(journal.records.single.entries.single.method, isEmpty);
    },
  );
}
