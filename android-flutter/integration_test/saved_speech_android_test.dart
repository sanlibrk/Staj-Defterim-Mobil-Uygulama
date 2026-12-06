import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:staj_defteri/voice.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android AAC decoding and bundled Turkish speech work offline', (
    tester,
  ) async {
    const synthetic = String.fromEnvironment('STAJ_TEST_AUDIO_BASE64');
    expect(
      synthetic,
      isNotEmpty,
      reason:
          'Pass the checked-in synthetic fixture as STAJ_TEST_AUDIO_BASE64.',
    );
    final cache = await getTemporaryDirectory();
    final allowed = Directory('${cache.path}/StajDefteriVoiceDrafts');
    await allowed.create(recursive: true);
    final scratch = await allowed.createTemp('emulator-only-');
    addTearDown(() => scratch.delete(recursive: true));
    final file = await File(
      '${scratch.path}/synthetic-tr.m4a',
    ).writeAsBytes(base64Decode(synthetic), flush: true);
    final voice = VoiceBridge.instance;

    final transcript = await voice
        .transcribeSaved(file)
        .timeout(const Duration(seconds: 90));
    expect(transcript.toLowerCase(), contains('dosya'));

    await expectLater(
      voice.transcribeSaved(File('${scratch.path}/missing.m4a')),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'saved_speech_missing',
        ),
      ),
    );
    final invalid = await File(
      '${scratch.path}/invalid.m4a',
    ).writeAsBytes(const [0, 1, 2]);
    await expectLater(
      voice.transcribeSaved(invalid),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'saved_speech_failed',
        ),
      ),
    );
    expect(await file.exists(), isTrue);
  });
}
