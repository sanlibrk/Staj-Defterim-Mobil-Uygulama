import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:staj_defteri/docx.dart';
import 'package:staj_defteri/journal.dart';

void main() {
  test(
    'Word document contains editable fields, dates, images and captions',
    () async {
      final root = await Directory.systemTemp.createTemp('staj-word');
      addTearDown(() => root.delete(recursive: true));
      final pictures = Directory('${root.path}/pictures')..createSync();
      final output = Directory('${root.path}/output')..createSync();
      final photo = JournalPhoto(caption: 'Staj & iş');
      final bytes = img.encodeJpg(img.Image(width: 8, height: 5));
      File('${pictures.path}/${photo.id}.jpg').writeAsBytesSync(bytes);
      final internship = Internship(
        studentName: 'Ada Öğrenci',
        workplace: 'Örnek',
        entries: [
          JournalEntry(date: '2026-07-02', work: 'İkinci'),
          JournalEntry(
            date: '2026-07-01',
            work: 'İlk <iş>\nikinci\tsatır',
            photos: [photo],
          ),
        ],
      );
      final result = await exportWord(internship, pictures, output);
      expect(result, endsWith(docxName));
      final zip = ZipDecoder().decodeBytes(
        File(result).readAsBytesSync(),
        verify: true,
      );
      String part(String name) => utf8.decode(zip.findFile(name)!.content);
      final document = part('word/document.xml');
      expect(document, contains('Ada Öğrenci'));
      expect(document, contains('İlk &lt;iş&gt;'));
      expect(document, contains('<w:br/>'));
      expect(document, contains('<w:tab/>'));
      expect(
        document.indexOf('01.07.2026'),
        lessThan(document.indexOf('02.07.2026')),
      );
      expect(RegExp('<w:pageBreakBefore/>').allMatches(document), hasLength(2));
      expect(document, contains('descr="Staj &amp; iş"'));
      expect(part('word/styles.xml'), contains('w:sz w:val="22"'));
      expect(
        part('word/_rels/document.xml.rels'),
        contains('Target="media/foto-1.jpg"'),
      );
      expect(zip.findFile('word/media/foto-1.jpg')!.content, bytes);
      expect(await exportWord(internship, pictures, output), isNot(result));
    },
  );
  test('single day export has own title, safe name, no cover page break or other metadata', () async {
    final root = await Directory.systemTemp.createTemp('staj-word-day');
    addTearDown(() => root.delete(recursive: true));
    final internship = Internship(studentName: 'Ada', school: 'SCHOOL_SECRET', workplace: 'Örnek',
      entries: [JournalEntry(date: '2026-07-01', work: 'Tek gün.')]);
    final result = await exportWord(internship, root, root, singleDay: true);
    expect(result, endsWith('Staj Defteri - 2026-07-01.docx'));
    final zip = ZipDecoder().decodeBytes(File(result).readAsBytesSync(), verify: true);
    final body = utf8.decode(zip.findFile('word/document.xml')!.content);
    expect(body, contains('Günlük Staj Kaydı'));
    expect(body, contains('Tek gün.'));
    expect(body, isNot(contains('SCHOOL_SECRET')));
    expect(body, isNot(contains('<w:pageBreakBefore/>')));
  });
  test('missing image does not publish a partial document', () async {
    final root = await Directory.systemTemp.createTemp('staj-word-error');
    addTearDown(() => root.delete(recursive: true));
    final internship = Internship(
      entries: [
        JournalEntry(photos: [JournalPhoto()]),
      ],
    );
    await expectLater(
      exportWord(internship, root, root),
      throwsA(isA<JournalException>()),
    );
    expect(root.listSync(), isEmpty);
  });
}
