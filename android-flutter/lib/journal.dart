import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();
String localDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime readDay(String value) {
  final date = DateTime.tryParse('${value}T12:00:00Z');
  if (date == null ||
      date.year < 1 ||
      date.year > 9999 ||
      localDay(date) != value) {
    throw const FormatException('Geçersiz tarih.');
  }
  return date;
}

String dayLabel(String iso) {
  final d = readDay(iso);
  const months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

class JournalPhoto {
  final String id;
  final String caption;
  JournalPhoto({String? id, this.caption = ''}) : id = id ?? uuid.v4();
  factory JournalPhoto.fromJson(Map<String, dynamic> j) =>
      JournalPhoto(id: j['id'] as String, caption: j['caption'] as String);
  Map<String, dynamic> toJson() => {'id': id, 'caption': caption};
}

class JournalEntry {
  final String id, date, work, method, result, learning;
  final List<JournalPhoto> photos;
  JournalEntry({
    String? id,
    String? date,
    this.work = '',
    this.method = '',
    this.result = '',
    this.learning = '',
    List<JournalPhoto> photos = const [],
  }) : id = id ?? uuid.v4(),
       date = date ?? localDay(DateTime.now()),
       photos = List.unmodifiable(photos);
  List<String> get fields => [work, method, result, learning];
  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
    id: j['id'] as String,
    date: localDay(readDay(j['date'] as String)),
    work: j['work'] as String,
    method: j['method'] as String,
    result: j['result'] as String,
    learning: j['learning'] as String,
    photos: (j['photos'] as List)
        .map((e) => JournalPhoto.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'work': work,
    'method': method,
    'result': result,
    'learning': learning,
    'photos': photos,
  };
}

class Internship {
  final String id,
      studentName,
      school,
      department,
      studentNumber,
      workplace,
      startDate,
      endDate;
  final List<JournalEntry> entries;
  Internship({
    String? id,
    this.studentName = '',
    this.school = '',
    this.department = '',
    this.studentNumber = '',
    this.workplace = '',
    String? startDate,
    String? endDate,
    List<JournalEntry> entries = const [],
  }) : id = id ?? uuid.v4(),
       startDate = startDate ?? localDay(DateTime.now()),
       endDate = endDate ?? localDay(DateTime.now()),
       entries = List.unmodifiable(entries);
  String get range => '${dayLabel(startDate)} – ${dayLabel(endDate)}';
  Internship withEntries(List<JournalEntry> values) => Internship(
    id: id,
    studentName: studentName,
    school: school,
    department: department,
    studentNumber: studentNumber,
    workplace: workplace,
    startDate: startDate,
    endDate: endDate,
    entries: values,
  );
  factory Internship.fromJson(Map<String, dynamic> j) => Internship(
    id: j['id'] as String,
    studentName: j['studentName'] as String,
    school: j['school'] as String,
    department: j['department'] as String,
    studentNumber: j['studentNumber'] as String,
    workplace: j['workplace'] as String,
    startDate: localDay(readDay(j['startDate'] as String)),
    endDate: localDay(readDay(j['endDate'] as String)),
    entries: (j['entries'] as List)
        .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'studentName': studentName,
    'school': school,
    'department': department,
    'studentNumber': studentNumber,
    'workplace': workplace,
    'startDate': startDate,
    'endDate': endDate,
    'entries': entries,
  };
}

class JournalException implements Exception {
  final String message;
  const JournalException(this.message);
  @override
  String toString() => message;
}

class Journal extends ChangeNotifier {
  final Directory directory;
  Journal(this.directory);
  File get _index => File('${directory.path}/journal.json');
  Directory get _photos => Directory('${directory.path}/photos');
  File photoFile(String id) {
    if (!RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(id)) {
      throw const JournalException('Kaydedilen fotoğraf açılamadı.');
    }
    return File('${_photos.path}/$id.jpg');
  }

  List<Internship> _records = [];
  List<Internship> get records => List.unmodifiable(_records);
  Internship? record(String id) =>
      _records.where((e) => e.id == id).firstOrNull;
  bool loading = true;
  String? error;
  Future<void> _queue = Future.value();
  Future<void> get idle => _queue;

  Future<void> _serialized(Future<void> Function() work) {
    final result = _queue.then((_) => work());
    _queue = result.then((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<void> open() => _serialized(() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await directory.create(recursive: true);
      await _photos.create(recursive: true);
      if (await _index.exists()) {
        final json =
            jsonDecode(await _index.readAsString()) as Map<String, dynamic>;
        if (json['version'] != 1) {
          throw const JournalException(
            'Staj defteri dosyası bu uygulama sürümüyle açılamıyor.',
          );
        }
        _records = (json['internships'] as List)
            .map((i) => Internship.fromJson(i as Map<String, dynamic>))
            .toList();
      } else {
        _records = [];
      }
      // Do not touch images until the complete metadata file is readable.
      await _clean();
    } catch (e) {
      error = e is JournalException
          ? e.message
          : 'Cihazdaki staj defteri açılamadı.';
    } finally {
      loading = false;
      notifyListeners();
    }
  });

  Set<String> _ids() => _records
      .expand((x) => x.entries)
      .expand((x) => x.photos)
      .map((x) => x.id)
      .toSet();
  Future<void> _clean() async {
    final allowed = _ids().map((id) => '$id.jpg').toSet();
    try {
      await for (final entity in _photos.list(followLinks: false)) {
        if (entity is File && !allowed.contains(entity.uri.pathSegments.last)) {
          try {
            await entity.delete();
          } on FileSystemException {
            /* best effort */
          }
        }
      }
    } on FileSystemException {
      /* never mask the journal */
    }
  }

  Future<void> _commit(
    List<Internship> next, [
    Map<String, Uint8List> images = const {},
  ]) async {
    if (loading || error != null) {
      throw const JournalException('Cihazdaki staj defteri açılamadı.');
    }
    final staging = File('${directory.path}/.journal.tmp');
    final created = <File>[];
    try {
      for (final e in images.entries) {
        final photo = photoFile(e.key);
        if (await photo.exists()) {
          throw const JournalException('Fotoğraflardan biri kaydedilemedi.');
        }
        // Metadata is committed last; interrupted writes leave only unreferenced photos.
        created.add(photo);
        await photo.writeAsBytes(e.value, flush: true);
      }
      await staging.writeAsString(
        jsonEncode({'version': 1, 'internships': next}),
        flush: true,
      );
      await staging.rename(_index.path);
    } catch (_) {
      for (final f in [staging, ...created]) {
        try {
          if (await f.exists()) await f.delete();
        } on FileSystemException {
          /* cleanup on next open */
        }
      }
      throw const JournalException(
        'Değişiklikler cihaza kaydedilemedi. Yeniden deneyin.',
      );
    }
    _records = next;
    notifyListeners();
    await _clean();
  }

  Future<void> saveInternship(Internship value) => _serialized(() async {
    if (value.studentName.trim().isEmpty || value.workplace.trim().isEmpty) {
      throw const JournalException('Ad soyad ve staj yeri zorunludur.');
    }
    readDay(value.startDate);
    readDay(value.endDate);
    if (value.endDate.compareTo(value.startDate) < 0) {
      throw const JournalException(
        'Bitiş tarihi başlangıç tarihinden önce olamaz.',
      );
    }
    final next = _records.toList();
    final index = next.indexWhere((item) => item.id == value.id);
    final cleaned = Internship(
      id: value.id,
      studentName: value.studentName.trim(),
      school: value.school,
      department: value.department,
      studentNumber: value.studentNumber,
      workplace: value.workplace.trim(),
      startDate: value.startDate,
      endDate: value.endDate,
      entries: index < 0 ? [] : next[index].entries,
    );
    if (index < 0) {
      next.add(cleaned);
    } else {
      next[index] = cleaned;
    }
    await _commit(next);
  });

  Future<void> deleteInternship(String id) => _serialized(() async {
    await _commit(_records.where((i) => i.id != id).toList());
  });
  Future<void> saveEntry(
    String internshipId,
    JournalEntry value,
    Map<String, Uint8List> images,
  ) => _serialized(() async {
    readDay(value.date);
    final index = _records.indexWhere((x) => x.id == internshipId);
    if (index < 0) throw const JournalException('Staj kaydı bulunamadı.');
    final internship = _records[index];
    if (internship.entries.any(
      (x) => x.id != value.id && x.date == value.date,
    )) {
      throw const JournalException(
        'Bu stajda seçilen tarihe ait bir günlük kaydı zaten var.',
      );
    }
    final old = internship.entries.where((x) => x.id == value.id).firstOrNull;
    final ids = value.photos.map((x) => x.id).toSet();
    final newIds = ids.difference(old?.photos.map((x) => x.id).toSet() ?? {});
    if (ids.length != value.photos.length ||
        !setEquals(newIds, images.keys.toSet()) ||
        newIds.intersection(_ids()).isNotEmpty ||
        images.values.any(
          (x) => x.length < 3 || x[0] != 255 || x[1] != 216 || x[2] != 255,
        )) {
      throw const JournalException(
        'Fotoğraflardan biri kaydedilemedi. Fotoğrafı yeniden ekleyin.',
      );
    }
    final entries = [
      ...internship.entries.where((e) => e.id != value.id),
      value,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final next = _records.toList()..[index] = internship.withEntries(entries);
    await _commit(next, images);
  });
  Future<void> deleteEntry(String internshipId, String entryId) =>
      _serialized(() async {
        final index = _records.indexWhere((x) => x.id == internshipId);
        if (index < 0) throw const JournalException('Staj kaydı bulunamadı.');
        final old = _records[index];
        final next = _records.toList()
          ..[index] = old.withEntries(
            old.entries.where((e) => e.id != entryId).toList(),
          );
        await _commit(next);
      });
}
