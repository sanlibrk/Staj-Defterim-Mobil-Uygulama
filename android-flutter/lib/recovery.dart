import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'journal.dart';

/// Android may destroy the UI while another app handles image selection. Keep
/// the last externally interrupted draft in the app-private, non-backed-up area.
/// It only becomes a journal entry when the user presses Kaydet.
class DraftRecovery {
  final Journal journal;
  DraftRecovery(this.journal);
  Directory get _directory =>
      Directory('${journal.directory.path}/picker-draft');
  File get _metadata => File('${_directory.path}/draft.json');
  File _image(String id) {
    if (!RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(id)) {
      throw const FormatException('Invalid image id');
    }
    return File('${_directory.path}/$id.jpg');
  }

  File _voice(String id) {
    if (!RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(id)) {
      throw const FormatException('Invalid voice id');
    }
    return File('${_directory.path}/$id.m4a');
  }

  Future<void> write(EditorDraft draft) async {
    await _directory.create(recursive: true);
    for (final image in draft.images.entries) {
      final file = _image(image.key);
      if (!await file.exists()) {
        await file.writeAsBytes(image.value, flush: true);
      }
    }
    for (final recording in draft.audioFiles.entries) {
      final destination = _voice(recording.key);
      if (recording.value.path != destination.path &&
          !await destination.exists()) {
        final staged = await recording.value.copy('${destination.path}.tmp');
        await staged.rename(destination.path);
      }
    }
    await File('${_metadata.path}.tmp')
        .writeAsString(
          jsonEncode({
            'version': 1,
            'internship': draft.internshipId,
            'isNew': draft.isNew,
            'entry': draft.entry,
            'imageIds': draft.images.keys.toList(),
            'audioIds': draft.audioFiles.keys.toList(),
          }),
          flush: true,
        )
        .then((file) => file.rename(_metadata.path));
    final keep = {
      _metadata.path,
      ...draft.images.keys.map((id) => _image(id).path),
      ...draft.audioFiles.keys.map((id) => _voice(id).path),
    };
    await for (final f in _directory.list(followLinks: false)) {
      if (f is File && !keep.contains(f.path)) {
        try {
          await f.delete();
        } on FileSystemException {
          /* best effort */
        }
      }
    }
  }

  Future<EditorDraft?> read() async {
    if (!await _metadata.exists()) return null;
    final data =
        jsonDecode(await _metadata.readAsString()) as Map<String, dynamic>;
    if (data['version'] != 1) {
      throw const FormatException('Invalid draft version');
    }
    final images = <String, Uint8List>{};
    for (final id in (data['imageIds'] as List).cast<String>()) {
      images[id] = await _image(id).readAsBytes();
    }
    final audioFiles = <String, File>{};
    for (final id in ((data['audioIds'] as List?) ?? const []).cast<String>()) {
      audioFiles[id] = _voice(id);
    }
    return EditorDraft(
      data['internship'] as String,
      JournalEntry.fromJson(data['entry'] as Map<String, dynamic>),
      data['isNew'] as bool,
      images,
      audioFiles: audioFiles,
    );
  }

  Future<void> clear() async {
    if (await _directory.exists()) await _directory.delete(recursive: true);
  }
}

class EditorDraft {
  final String internshipId;
  final JournalEntry entry;
  final bool isNew;
  final Map<String, Uint8List> images;
  final Map<String, File> audioFiles;
  EditorDraft(
    this.internshipId,
    this.entry,
    this.isNew,
    this.images, {
    this.audioFiles = const {},
  });
}
