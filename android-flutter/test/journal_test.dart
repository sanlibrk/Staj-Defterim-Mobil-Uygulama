import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:staj_defteri/journal.dart';

void main() {
  late Directory root;
  late Journal store;
  late Internship item;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('staj-journal-test');
    store = Journal(root);
    await store.open();
    item = Internship(
      studentName: ' Ada Öğrenci ',
      workplace: ' Örnek Kurum ',
      startDate: '2026-06-01',
      endDate: '2026-06-30',
    );
    await store.saveInternship(item);
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });
  test('date-only persists, invalid dates never normalize', () {
    expect(localDay(readDay('2024-02-29')), '2024-02-29');
    expect(() => readDay('2026-02-29'), throwsFormatException);
    expect(dayLabel('2026-06-01'), '1 Haziran 2026');
  });
  test(
    'round trips metadata and retained photos, then removes unreferenced files',
    () async {
      final photo = JournalPhoto(caption: 'Şekil <1>');
      final entry = JournalEntry(
        date: '2026-06-02',
        work: 'Türkçe çığ',
        photos: [photo],
      );
      final bytes = img.encodeJpg(img.Image(width: 8, height: 4));
      await store.saveEntry(item.id, entry, {photo.id: bytes});
      await store.saveInternship(
        Internship(id: item.id, studentName: 'Ada', workplace: 'Yeni Kurum'),
      );
      final reopened = Journal(root);
      await reopened.open();
      expect(reopened.error, isNull);
      final data = reopened.records.single;
      expect(data.workplace, 'Yeni Kurum');
      expect(data.entries.single.work, 'Türkçe çığ');
      expect(await reopened.photoFile(photo.id).readAsBytes(), bytes);
      await reopened.saveEntry(
        item.id,
        JournalEntry(
          id: entry.id,
          date: entry.date,
          photos: [JournalPhoto(id: photo.id, caption: 'Düzenlenen')],
        ),
        {},
      );
      expect(await reopened.photoFile(photo.id).exists(), isTrue);
      await reopened.deleteEntry(item.id, entry.id);
      expect(await reopened.photoFile(photo.id).exists(), isFalse);
      await reopened.deleteInternship(item.id);
      expect(reopened.records, isEmpty);
    },
  );
  test(
    'duplicate dates and invalid attachment updates do not commit',
    () async {
      final first = JournalEntry(date: '2026-06-02');
      await store.saveEntry(item.id, first, {});
      await expectLater(
        store.saveEntry(item.id, JournalEntry(date: first.date), {}),
        throwsA(isA<JournalException>()),
      );
      await expectLater(
        store.saveEntry(item.id, JournalEntry(photos: [JournalPhoto()]), {}),
        throwsA(isA<JournalException>()),
      );
      expect(store.record(item.id)!.entries.single.id, first.id);
    },
  );
  test('corrupted metadata is not reset or modified', () async {
    final f = File('${root.path}/journal.json');
    await f.writeAsString('corrupt');
    final other = Journal(root);
    await other.open();
    expect(other.error, isNotNull);
    await expectLater(
      other.saveInternship(item),
      throwsA(isA<JournalException>()),
    );
    expect(await f.readAsString(), 'corrupt');
  });
}
