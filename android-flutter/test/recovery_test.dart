import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:staj_defteri/docx.dart';
import 'package:staj_defteri/journal.dart';
import 'package:staj_defteri/recovery.dart';

void main() {
  test('Android picker recovery does not save an unconfirmed entry', () async {
    final directory = await Directory.systemTemp.createTemp('staj-recovery-');
    addTearDown(() => directory.delete(recursive: true));
    final journal = Journal(directory);
    await journal.open();
    final internship = Internship(studentName: 'Ada', workplace: 'Örnek');
    await journal.saveInternship(internship);
    final photo = JournalPhoto(caption: 'Taslak fotoğraf');
    final entry = JournalEntry(work: 'Taslak çalışma', photos: [photo]);
    final bytes = img.encodeJpg(img.Image(width: 8, height: 5));
    await DraftRecovery(
      journal,
    ).write(EditorDraft(internship.id, entry, true, {photo.id: bytes}));
    final reopened = Journal(directory);
    await reopened.open();
    expect(reopened.records.single.entries, isEmpty);
    final recovered = await DraftRecovery(reopened).read();
    expect(recovered!.entry.work, 'Taslak çalışma');
    expect(recovered.entry.photos.single.caption, 'Taslak fotoğraf');
    expect(recovered.images[photo.id], bytes);
    await DraftRecovery(reopened).clear();
    expect(await DraftRecovery(reopened).read(), isNull);
  });

  test(
    'photo normalization limits dimensions and chooses an opaque white background',
    () {
      final original = img.Image(width: 2000, height: 10, numChannels: 4);
      final jpeg = normalizedJpeg(Uint8List.fromList(img.encodePng(original)));
      final image = img.decodeJpg(jpeg)!;
      expect(image.width, 1800);
      expect(image.getPixel(0, 0).r, greaterThan(240));
      expect(image.exif.isEmpty, isTrue);
    },
  );
}
