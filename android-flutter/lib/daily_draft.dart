/// A deterministic draft from the student's words. Nothing is invented,
/// and photo captions remain attached to their photos, not repeated in Word.
class DailyDraft {
  final String work;
  final List<String> photoCaptions;
  const DailyDraft(this.work, this.photoCaptions);

  static DailyDraft fromNotes({
    required String existingWork,
    required String shortNotes,
    required String dictation,
    required List<String> photoCaptions,
  }) {
    final written = existingWork.trimRight();
    final sections = <String>[if (written.isNotEmpty) written];
    for (final (label, raw) in [
      ('Kısa notlar', shortNotes),
      ('Konuşma dökümü', dictation),
    ]) {
      final supplied = raw.trim();
      if (supplied.isEmpty ||
          sections.any((part) => part.trim().contains(supplied))) {
        continue;
      }
      sections.add('$label\n$supplied');
    }
    return DailyDraft(
      sections.join('\n\n'),
      List.unmodifiable(
        photoCaptions
            .map((caption) => caption.trim())
            .where((caption) => caption.isNotEmpty),
      ),
    );
  }
}
