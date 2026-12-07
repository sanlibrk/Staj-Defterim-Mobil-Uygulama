import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

class VoiceCapture {
  final File file;
  final int durationMs;
  const VoiceCapture(this.file, this.durationMs);

  factory VoiceCapture.fromMap(Map<Object?, Object?> map) {
    final path = map['path'];
    final length = map['durationMs'];
    if (path is! String || length is! int || length < 300) {
      throw const FormatException('Geçersiz ses kaydı.');
    }
    return VoiceCapture(File(path), length);
  }
}

class VoiceEvent {
  final String name;
  final VoiceCapture? capture;
  final String? message;
  const VoiceEvent(this.name, [this.capture, this.message]);
}

class VoiceBridge {
  static final instance = VoiceBridge._();
  static const channel = MethodChannel('com.sanlibrk.stajdefteri/voice');
  final _events = StreamController<VoiceEvent>.broadcast();
  Stream<VoiceEvent> get events => _events.stream;

  VoiceBridge._() {
    channel.setMethodCallHandler((call) async {
      if (call.method == 'recordingStopped' && call.arguments is Map) {
        try {
          final capture = VoiceCapture.fromMap(call.arguments as Map);
          _events.add(VoiceEvent(call.method, capture));
        } on FormatException {
          _events.add(const VoiceEvent('recordingInterrupted'));
        }
      } else {
        _events.add(
          VoiceEvent(
            call.method,
            null,
            call.arguments is String ? call.arguments as String : null,
          ),
        );
      }
    });
  }

  Future<void> start() => channel.invokeMethod<void>('start');
  Future<String> transcribeSaved(File file) async =>
      await channel.invokeMethod<String>('transcribeSaved', {
        'path': file.path,
      }) ??
      '';
  Future<void> cancelSavedTranscription() =>
      channel.invokeMethod<void>('cancelSavedTranscription');
  Future<void> startDictation() => channel.invokeMethod<void>('startDictation');
  Future<void> finishDictation() =>
      channel.invokeMethod<void>('finishDictation');
  Future<void> cancelDictation() =>
      channel.invokeMethod<void>('cancelDictation');
  Future<VoiceCapture> stop() async => VoiceCapture.fromMap(
    await channel.invokeMapMethod<Object?, Object?>('stop') ?? const {},
  );
  Future<void> cancel() => channel.invokeMethod<void>('cancel');
  Future<void> play(File file) =>
      channel.invokeMethod<void>('play', {'path': file.path});
  Future<void> pause() => channel.invokeMethod<void>('pause');
  Future<void> stopPlayback() => channel.invokeMethod<void>('stopPlayback');
  Future<void> openSettings() => channel.invokeMethod<void>('openSettings');
}

String voiceDuration(int millis) {
  final seconds = millis ~/ 1000;
  final minutes = seconds ~/ 60;
  return '${minutes.toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
