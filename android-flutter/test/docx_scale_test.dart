import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:staj_defteri/docx.dart';
import 'package:staj_defteri/journal.dart';

void main() {
  test('30 günlük fotoğraflı stajın tamamı DOCX’e yazılır', () async {
    final dir = await Directory.systemTemp.createTemp('staj-long-export-');
    addTearDown(() => dir.delete(recursive: true));
    final journal = Journal(dir);
    await journal.open();
    final internship = Internship(
      studentName: 'Ada Örnek',
      department: 'Bilgisayar Mühendisliği',
      school: 'Örnek Üniversite',
      workplace: 'Örnek Atölye',
      startDate: '2026-07-01',
      endDate: '2026-07-30',
    );
    await journal.saveInternship(internship);
    final photo = img.Image(width: 150, height: 100);
    img.fill(photo, color: img.ColorRgb8(80, 110, 165));
    final jpeg = img.encodeJpg(photo);
    for (var day = 1; day <= 30; day++) {
      final photos = [
        JournalPhoto(caption: '$day. gün, çalışma ortamı'),
        JournalPhoto(caption: '$day. gün, son kontrol'),
      ];
      await journal.saveEntry(
        internship.id,
        JournalEntry(
          date: localDay(DateTime(2026, 7, day)),
          work: '$day. gün için deneme kaydı.',
          method: 'Örnek verilerle çalıştım.',
          result: 'Deneme tamamlandı.',
          learning: 'Kayıtların doğruluğunu denetledim.',
          photos: photos,
        ),
        {for (final image in photos) image.id: jpeg},
      );
    }
    final document = journal.records.single;
    final source = Directory('${dir.path}/photos');
    final destination = Directory('${dir.path}/output');
    final complete = await exportWord(document, source, destination);
    final zip = ZipDecoder().decodeBytes(
      await File(complete).readAsBytes(),
      verify: true,
    );
    expect(
      zip.files.where((file) => file.name.startsWith('word/media/')),
      hasLength(60),
    );
    final xml = utf8.decode(zip.findFile('word/document.xml')!.content);
    expect(RegExp('<w:pageBreakBefore/>').allMatches(xml), hasLength(30));
    expect(xml, contains('30.07.2026'));
    expect(xml, contains('30. gün, son kontrol'));
    final fixture = Platform.environment['STAJ_DOCX_TEST_FIXTURE'];
    if (fixture != null && fixture.isNotEmpty) {
      final short = await exportWord(
        document.withEntries(document.entries.take(2).toList()),
        source,
        destination,
      );
      await File(short).copy(fixture);
    }
  });
}
