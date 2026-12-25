import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import 'docx_templates.dart';
import 'journal.dart';

const docxMime =
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
const docxName = 'Staj Defteri.docx';
const fields = ['Ne yaptım', 'Nasıl yaptım', 'Sonuç', 'Öğrendiklerim'];

Uint8List normalizedJpeg(Uint8List data) {
  final decoded = img.decodeImage(data);
  if (decoded == null) throw const JournalException('Fotoğraf hazırlanamadı.');
  var image = img.bakeOrientation(decoded);
  if (max(image.width, image.height) > 1800) {
    image = img.copyResize(
      image,
      width: image.width >= image.height ? 1800 : null,
      height: image.height > image.width ? 1800 : null,
      interpolation: img.Interpolation.average,
    );
  }
  // Copy pixels into a new image so EXIF (including location) and extra metadata aren't kept.
  final clean = img.Image(
    width: image.width,
    height: image.height,
    numChannels: 3,
  );
  img.fill(clean, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(clean, image);
  return img.encodeJpg(clean, quality: 82);
}

String _escape(String text, {bool attribute = false}) {
  final out = StringBuffer();
  for (final c in text.runes) {
    out.write(switch (c) {
      38 => '&amp;',
      60 => '&lt;',
      62 => '&gt;',
      34 => '&quot;',
      39 => '&apos;',
      9 || 10 || 13 when attribute => '&#$c;',
      9 || 10 || 13 => String.fromCharCode(c),
      >= 32 && <= 0xd7ff ||
      >= 0xe000 && <= 0xfffd ||
      >= 0x10000 && <= 0x10ffff => String.fromCharCode(c),
      _ => '',
    });
  }
  return out.toString();
}

String _paragraph(String text, {String style = 'Normal', bool start = false}) {
  final content = text
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n')
      .map(
        (line) => line
            .split('\t')
            .map((word) => '<w:t xml:space="preserve">${_escape(word)}</w:t>')
            .join('<w:tab/>'),
      )
      .join('<w:br/>');
  return '<w:p><w:pPr><w:pStyle w:val="$style"/>${start ? '<w:pageBreakBefore/>' : ''}</w:pPr><w:r>$content</w:r></w:p>';
}

String _date(String date) => date.split('-').reversed.join('.');
void _add(ZipFileEncoder zip, String name, String text) {
  final bytes = utf8.encode(text);
  zip.addArchiveFile(ArchiveFile(name, bytes.length, bytes));
}

const _startRels =
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>';

/// Never publishes partial archives. Runs off the UI isolate and feeds media to the
/// ZIP writer one image at a time, instead of retaining a whole journal of photos.
Future<String> exportWord(
  Internship internship,
  Directory source,
  Directory destination, {
  bool singleDay = false,
}) => compute(_export, (internship.toJsonDeep(), source.path, destination.path, singleDay));
String _export((Map<String, dynamic>, String, String, bool) request) {
  final (record, photoDir, outputDir, singleDay) = request;
  final data = Internship.fromJson(record);
  final directory = Directory('$outputDir/${uuid.v4()}')
    ..createSync(recursive: true);
  final staging = File('${directory.path}/.partial');
  if (singleDay && data.entries.length != 1) {
    directory.deleteSync(recursive: true);
    throw const JournalException('Tek gün için bir günlük seçin.');
  }
  final name = singleDay ? 'Staj Defteri - ${data.entries.single.date}.docx' : docxName;
  final target = File('${directory.path}/$name');
  final zip = ZipFileEncoder();
  var opened = false;
  try {
    zip.create(staging.path);
    opened = true;
    _add(zip, '[Content_Types].xml', contentTypes);
    _add(zip, '_rels/.rels', packageRelationships);
    _add(zip, 'word/styles.xml', styles);
    final body = StringBuffer(_paragraph(singleDay ? 'Günlük Staj Kaydı' : 'Staj Defteri', style: 'Title'));
    final labels = [
      'Öğrenci',
      if (!singleDay) ...['Öğrenci numarası', 'Okul', 'Bölüm'],
      'Staj yeri',
      if (!singleDay) ...['Başlangıç tarihi', 'Bitiş tarihi'],
    ];
    final values = [
      data.studentName,
      if (!singleDay) ...[data.studentNumber, data.school, data.department],
      data.workplace,
      if (!singleDay) ...[_date(data.startDate), _date(data.endDate)],
    ];
    for (var i = 0; i < labels.length; i++) {
      body.write(_paragraph(labels[i], style: 'Label'));
      body.write(_paragraph(values[i]));
    }
    final rels = StringBuffer(_startRels);
    final entries = data.entries.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    var number = 0;
    for (final entry in entries) {
      body.write(_paragraph(_date(entry.date), style: 'Heading1', start: !singleDay));
      for (var i = 0; i < fields.length; i++) {
        body.write(_paragraph(fields[i], style: 'Heading2'));
        body.write(_paragraph(entry.fields[i]));
      }
      if (entry.photos.isNotEmpty) {
        body.write(_paragraph('Fotoğraflar', style: 'Heading2'));
      }
      for (final photo in entry.photos) {
        if (!RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(photo.id)) {
          throw const JournalException(
            'Belge için gerekli fotoğraf açılamadı.',
          );
        }
        final file = File('$photoDir/${photo.id}.jpg');
        if (!file.existsSync()) {
          throw const JournalException(
            'Belge için gerekli fotoğraf bulunamadı.',
          );
        }
        final bytes = file.readAsBytesSync();
        final decoded = img.decodeJpg(bytes);
        if (decoded == null) {
          throw const JournalException(
            'Belgedeki fotoğraflardan biri okunamadı.',
          );
        }
        final part = 'media/foto-${++number}.jpg';
        final rel = 'rId${number + 1}';
        zip.addArchiveFile(ArchiveFile('word/$part', bytes.length, bytes));
        rels.write(
          '<Relationship Id="$rel" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="$part"/>',
        );
        final scale = min(
          6.2 * 914400 / decoded.width,
          4.5 * 914400 / decoded.height,
        );
        final drawing = photoTemplate
            .replaceAll('__NUMBER__', '$number')
            .replaceAll('__REL__', rel)
            .replaceAll('__CX__', '${max(1, (scale * decoded.width).floor())}')
            .replaceAll('__CY__', '${max(1, (scale * decoded.height).floor())}')
            .replaceAll(
              '__KEEP__',
              photo.caption.isEmpty ? '' : '<w:keepNext/>',
            )
            .replaceAll(
              '__DESC__',
              _escape(
                photo.caption.isEmpty ? 'Staj fotoğrafı' : photo.caption,
                attribute: true,
              ),
            );
        body.write(drawing);
        if (photo.caption.isNotEmpty) {
          body.write(_paragraph(photo.caption, style: 'Caption'));
        }
      }
    }
    _add(
      zip,
      'word/_rels/document.xml.rels',
      '${rels.toString()}</Relationships>',
    );
    _add(
      zip,
      'word/document.xml',
      documentTemplate.replaceFirst('__BODY__', body.toString()),
    );
    zip.closeSync();
    opened = false;
    staging.renameSync(target.path);
    return target.path;
  } catch (e) {
    if (opened) {
      try {
        zip.closeSync();
      } catch (_) {
        /* best effort */
      }
    }
    try {
      directory.deleteSync(recursive: true);
    } catch (_) {
      /* best effort */
    }
    if (e is JournalException) rethrow;
    throw const JournalException(
      'Word belgesi oluşturulamadı. Cihaz depolamasını kontrol edin.',
    );
  }
}

extension on Internship {
  Map<String, dynamic> toJsonDeep() =>
      jsonDecode(jsonEncode(this)) as Map<String, dynamic>;
}
