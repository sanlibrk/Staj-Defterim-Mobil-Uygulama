# Synthetic offline speech fixture

`synthetic-tr.m4a` is entirely synthetic eSpeak NG Turkish speech, not a real
student or personal recording. It says “saat üçte yeni bir dosya açtım”.
Sample pipeline: eSpeak NG 1.52.0 voice `tr` at speed 125, then FFmpeg AAC LC,
44,100 Hz, mono at 64 kbps, like the app recorder. The check looks for one
recognizable word; it is not a general accuracy benchmark.
