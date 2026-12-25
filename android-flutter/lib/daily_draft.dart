/// Deterministic draft from the student's actual notes; never invents facts.
class DailyDraft {
  final String work, method, result, learning;
  final List<String> photoCaptions;
  const DailyDraft(this.work, this.photoCaptions, {this.method = '', this.result = '', this.learning = ''});
  List<String> get fields => [work, method, result, learning];

  static String _join(String original, List<String> notes) {
    final seen = original.split(RegExp(r'\r?\n')).map((x) => x.trim()).toSet();
    var output = original;
    for (final line in notes.expand((note) => note.split(RegExp(r'\r?\n')))) {
      final text = line.trim();
      if (text.isEmpty) continue;
      final first = text.substring(0, 1);
      final upper = first == 'i' ? 'İ' : first == 'ı' ? 'I' : first.toUpperCase();
      final formatted = upper + text.substring(1) + ('.?!…:;'.contains(text.substring(text.length - 1)) ? '' : '.');
      if (seen.contains(text) || !seen.add(formatted)) continue;
      if (output.isNotEmpty && !output.endsWith('\n')) output += '\n';
      output += formatted;
    }
    return output;
  }

  static DailyDraft fromNotes({
    required String existingWork,
    required String shortNotes,
    required String dictation,
    required List<String> photoCaptions,
    String existingMethod = '',
    String existingResult = '',
    String existingLearning = '',
    String methodNotes = '',
    String resultNotes = '',
    String learningNotes = '',
    List<String> transcripts = const [],
  }) => DailyDraft(
    _join(existingWork, [shortNotes, dictation, ...transcripts]),
    List.unmodifiable(photoCaptions.map((caption) => caption.trim()).where((caption) => caption.isNotEmpty)),
    method: _join(existingMethod, [methodNotes]),
    result: _join(existingResult, [resultNotes]),
    learning: _join(existingLearning, [learningNotes]),
  );
}
