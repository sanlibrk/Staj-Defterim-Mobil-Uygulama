package com.sanlibrk.stajdefteri

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID

/** Activity-scoped voice notes. Audio is never uploaded or recorded in the background. */
internal class VoiceNotes(
    private val activity: MainActivity,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {
    private val buffer = File(activity.cacheDir, "StajDefteriVoiceDrafts")
    private var permissionReply: MethodChannel.Result? = null
    private var permissionAccepted = false
    private var permissionForDictation = false
    private var recognizer: SpeechRecognizer? = null
    private var foreground = true
    private val main = Handler(Looper.getMainLooper())
    private val decoder = Executors.newSingleThreadExecutor()
    private var conversionToken: Any? = null
    private var conversionRead: ParcelFileDescriptor? = null
    private var conversionWrite: ParcelFileDescriptor? = null
    private var conversionTimeout: Runnable? = null
    private var recordingTimeout: Runnable? = null
    private val maxRecordingMs = 60_000L
    private var recorder: MediaRecorder? = null
    private var current: File? = null
    private var startedAt = 0L
    private var player: MediaPlayer? = null
    private var playerPath: String? = null

    init {
        channel.setMethodCallHandler(this)
        // Remove only old drafts left by hard process kills. The journal's own
        // directory and in-progress recovery copies are never touched here.
        val cutoff = System.currentTimeMillis() - 24 * 60 * 60 * 1000L
        buffer.listFiles()?.filter { it.isFile && it.lastModified() < cutoff }?.forEach { it.delete() }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> requestMicrophone(result, false)
            "transcribe" -> transcribe(call.argument<String>("path"), result)
            "cancelTranscription" -> {
                clearTranscription()
                result.success(null)
            }
            "startDictation" -> {
                if (Build.VERSION.SDK_INT < 31 || !SpeechRecognizer.isOnDeviceRecognitionAvailable(activity)) {
                    result.error("dictation_unavailable", "Bu cihazda çevrim dışı konuşma tanıma yok. Kısa not yazabilir veya ses kaydı saklayabilirsiniz.", null)
                } else requestMicrophone(result, true)
            }
            "finishDictation" -> {
                try { recognizer?.stopListening(); result.success(null) }
                catch (_: Exception) { cancelDictation(); result.error("dictation_failed", "Konuşma dönüştürülemedi.", null) }
            }
            "cancelDictation" -> {
                cancelDictation()
                result.success(null)
            }
            "stop" -> {
                val saved = finishRecording()
                if (saved == null) result.error("recording_empty", "Ses kaydı çok kısa ya da kaydedilemedi.", null)
                else result.success(saved)
            }
            "cancel" -> {
                cancelRecording()
                result.success(null)
            }
            "play" -> play(call.argument<String>("path"), result)
            "pause" -> {
                try { player?.pause(); result.success(null) }
                catch (_: Exception) { stopPlayback(); result.error("playback_failed", "Ses kaydı duraklatılamadı.", null) }
            }
            "stopPlayback" -> {
                stopPlayback()
                result.success(null)
            }
            "openSettings" -> {
                try {
                    activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:${activity.packageName}")
                    })
                    result.success(null)
                } catch (_: Exception) {
                    result.error("settings_unavailable", "Uygulama ayarları açılamadı.", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun requestMicrophone(reply: MethodChannel.Result, dictation: Boolean) {
        if (recorder != null || recognizer != null || permissionReply != null || conversionToken != null) {
            reply.error("recording_busy", "Başka bir ses kaydı yapılıyor.", null)
            return
        }
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            startMicrophone(reply, dictation)
            return
        }
        val prefs = activity.getSharedPreferences("staj_voice_permission", 0)
        if (prefs.getBoolean("requested", false) &&
            !activity.shouldShowRequestPermissionRationale(Manifest.permission.RECORD_AUDIO)) {
            reply.error("microphone_blocked", "Mikrofon izni kapalı. Ayarlar’dan izin verebilirsiniz.", null)
            return
        }
        permissionReply = reply
        permissionForDictation = dictation
        prefs.edit().putBoolean("requested", true).apply()
        try {
            activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST_MICROPHONE)
        } catch (_: Exception) {
            permissionReply = null
            reply.error("microphone_denied", "Mikrofon izni istenemedi.", null)
        }
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != REQUEST_MICROPHONE) return
        val reply = permissionReply ?: return
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            if (!foreground) {
                permissionAccepted = true
            } else {
                permissionReply = null
                startMicrophone(reply, permissionForDictation)
            }
        } else {
            permissionReply = null
            val blocked = grantResults.isNotEmpty() &&
                !activity.shouldShowRequestPermissionRationale(Manifest.permission.RECORD_AUDIO)
            if (grantResults.isEmpty()) {
                activity.getSharedPreferences("staj_voice_permission", 0).edit().remove("requested").apply()
            }
            reply.error(
                if (blocked) "microphone_blocked" else "microphone_denied",
                if (blocked) "Mikrofon izni kapalı. Ayarlar’dan izin verebilirsiniz."
                else "Ses kaydı için mikrofon izni gerekiyor.",
                null,
            )
        }
    }

    private fun startMicrophone(reply: MethodChannel.Result, dictation: Boolean) {
        if (dictation) beginDictation(reply) else beginRecording(reply)
    }

    private fun beginDictation(reply: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 31) {
            reply.error("dictation_unavailable", "Çevrim dışı konuşma tanıma bu Android sürümünde yok.", null)
            return
        }
        try {
            stopPlayback()
            val speech = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
            recognizer = speech
            speech.setRecognitionListener(object : RecognitionListener {
                override fun onReadyForSpeech(params: Bundle?) { if (recognizer === speech) channel.invokeMethod("dictationReady", null) }
                override fun onBeginningOfSpeech() {}
                override fun onRmsChanged(rmsdB: Float) {}
                override fun onBufferReceived(buffer: ByteArray?) {}
                override fun onEndOfSpeech() {}
                override fun onPartialResults(partialResults: Bundle?) {}
                override fun onEvent(eventType: Int, params: Bundle?) {}
                override fun onResults(results: Bundle?) {
                    if (recognizer !== speech) return
                    val text = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        ?.firstOrNull()?.trim()
                    cancelDictation()
                    if (text.isNullOrEmpty()) {
                        channel.invokeMethod("dictationFailed", "Konuşma algılanmadı. Yeniden deneyin veya kısa not yazın.")
                    } else {
                        channel.invokeMethod("dictationResult", text)
                    }
                }
                override fun onError(error: Int) {
                    if (recognizer !== speech) return
                    cancelDictation()
                    val message = when (error) {
                        SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED, SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE,
                        SpeechRecognizer.ERROR_NETWORK, SpeechRecognizer.ERROR_NETWORK_TIMEOUT ->
                            "Türkçe çevrim dışı dil modeli bu cihazda kullanılamıyor. Kısa not yazabilir veya ses kaydı saklayabilirsiniz."
                        SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT ->
                            "Konuşma algılanmadı. Yeniden deneyin veya kısa not yazın."
                        else -> "Çevrim dışı konuşma dönüştürülemedi. Kısa not yazabilir veya ses kaydı saklayabilirsiniz."
                    }
                    channel.invokeMethod("dictationFailed", message)
                }
            })
            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "tr-TR")
                putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            }
            speech.startListening(intent)
            reply.success(null)
        } catch (_: Exception) {
            cancelDictation()
            reply.error("dictation_unavailable", "Türkçe çevrim dışı konuşma tanıma başlatılamadı. Kısa not yazabilir veya ses kaydı saklayabilirsiniz.", null)
        }
    }

    private fun cancelDictation() {
        val old = recognizer
        recognizer = null
        try { old?.cancel() } catch (_: Exception) { }
        try { old?.destroy() } catch (_: Exception) { }
    }

    private fun beginRecording(reply: MethodChannel.Result) {
        stopPlayback()
        if (!buffer.isDirectory && !buffer.mkdirs()) {
            reply.error("recording_failed", "Ses kaydı için depolama alanı kullanılamıyor.", null)
            return
        }
        val file = File(buffer, "${UUID.randomUUID()}.m4a")
        @Suppress("DEPRECATION")
        val media = try {
            if (Build.VERSION.SDK_INT >= 31) MediaRecorder(activity) else MediaRecorder()
        } catch (_: Exception) {
            reply.error("recording_failed", "Mikrofon kullanılamıyor.", null)
            return
        }
        current = file
        recorder = media
        try {
            media.setAudioSource(MediaRecorder.AudioSource.MIC)
            media.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            media.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            media.setAudioChannels(1)
            media.setAudioEncodingBitRate(64000)
            media.setAudioSamplingRate(44100)
            media.setMaxDuration(maxRecordingMs.toInt())
            media.setOnInfoListener { source, what, _ ->
                if (recorder === source && what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED) sendStopped()
            }
            media.setOutputFile(file.absolutePath)
            media.setOnErrorListener { source, _, _ ->
                if (recorder === source) {
                    cancelRecording()
                    channel.invokeMethod("recordingInterrupted", null)
                }
            }
            media.prepare()
            media.start()
            startedAt = SystemClock.elapsedRealtime()
            recordingTimeout = Runnable { if (recorder === media) sendStopped() }.also {
                main.postDelayed(it, maxRecordingMs)
            }
            reply.success(null)
        } catch (_: Exception) {
            cancelRecording()
            reply.error("recording_failed", "Mikrofon kullanılamıyor veya kayıt başlatılamadı.", null)
        }
    }

    private fun finishRecording(): Map<String, Any>? {
        val media = recorder ?: return null
        val file = current
        recordingTimeout?.let { main.removeCallbacks(it) }
        recordingTimeout = null
        val duration = (SystemClock.elapsedRealtime() - startedAt).coerceAtMost(maxRecordingMs)
        recorder = null
        current = null
        var valid = false
        try {
            media.stop()
            valid = duration >= 300 && file?.isFile == true && file.length() > 8
        } catch (_: Exception) { /* already stopped or a failed capture */ }
        finally { try { media.release() } catch (_: Exception) { } }
        if (!valid && file != null && duration >= 300) {
            try {
                val extractor = MediaExtractor()
                try {
                    extractor.setDataSource(file.absolutePath)
                    valid = extractor.trackCount > 0 && extractor.getTrackFormat(0).containsKey(MediaFormat.KEY_DURATION)
                } finally { extractor.release() }
            } catch (_: Exception) { }
        }
        if (!valid || file == null) {
            file?.delete()
            return null
        }
        return mapOf("path" to file.absolutePath, "durationMs" to duration)
    }

    private fun cancelRecording() {
        recordingTimeout?.let { main.removeCallbacks(it) }
        recordingTimeout = null
        val media = recorder
        recorder = null
        if (media != null) {
            try { media.stop() } catch (_: Exception) { }
            try { media.release() } catch (_: Exception) { }
        }
        current?.delete()
        current = null
    }

    private fun sendStopped() {
        val data = finishRecording()
        channel.invokeMethod(if (data == null) "recordingInterrupted" else "recordingStopped", data)
    }

    private fun privateAudio(raw: String?): File? {
        val file = try { raw?.let { File(it).canonicalFile } } catch (_: Exception) { null }
        return try {
            val roots = listOf(buffer, File(activity.filesDir, "journal/audio"), File(activity.filesDir, "journal/picker-draft"))
            file?.takeIf { it.extension == "m4a" && it.isFile &&
              roots.any { root -> it.path.startsWith(root.canonicalPath + File.separator) } }
        } catch (_: Exception) { null }
    }

    /**
     * Android 13+ file recognition uses an explicit PCM input and an on-device
     * service only. We accept only the segmented-file protocol, never a legacy
     * result from a recognizer that silently falls back to listening live.
     */
    private fun transcribe(raw: String?, reply: MethodChannel.Result) {
        val file = privateAudio(raw)
        if (file == null || recorder != null || recognizer != null || conversionToken != null) {
            reply.error("transcription_failed", "Ses notu açılamadı veya başka bir ses işlemi sürüyor.", null)
            return
        }
        if (Build.VERSION.SDK_INT < 33 || !SpeechRecognizer.isOnDeviceRecognitionAvailable(activity)) {
            reply.error("transcription_unavailable", "Bu cihazda kayıt için çevrimdışı Türkçe tanıma yok. Ses metnini elle düzenleyebilirsiniz.", null)
            return
        }
        // Existing microphone authorization is required by the system recognizer.
        // Do not prompt for new microphone permission for file conversion.
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            reply.error("transcription_unavailable", "Çevrimdışı sistem tanıyıcısı kullanılamıyor. Ses metnini elle düzenleyebilirsiniz.", null)
            return
        }
        stopPlayback()
        val token = Any()
        conversionToken = token
        conversionTimeout = Runnable {
            if (conversionToken === token) failTranscription("Dönüştürme zamanında tamamlanmadı. Ses notunuz korundu.")
        }.also { main.postDelayed(it, 60_000L) }
        decoder.submit {
            try {
                val pcm = decodeRecording(file)
                main.post { if (conversionToken === token) recognizeRecording(token, pcm) }
            } catch (_: Exception) {
                main.post { if (conversionToken === token) failTranscription("Ses notu okunamadı. Metni elle düzenleyebilirsiniz.") }
            }
        }
        reply.success(null)
    }

    private data class Pcm(val bytes: ByteArray, val rate: Int, val channels: Int)

    /** Decode bounded AAC/M4A to 16-bit linear PCM, without a temporary audio file. */
    private fun decodeRecording(file: File): Pcm {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        var started = false
        try {
            extractor.setDataSource(file.absolutePath)
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: error("no audio")
            val format = extractor.getTrackFormat(track)
            extractor.selectTrack(track)
            val media = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME) ?: error("no mime"))
            codec = media
            media.configure(format, null, null, 0)
            media.start()
            started = true
            val output = ByteArrayOutputStream()
            val info = MediaCodec.BufferInfo()
            var rate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            var inputDone = false
            var outputDone = false
            val deadline = SystemClock.elapsedRealtime() + 15_000L
            while (!outputDone) {
                check(SystemClock.elapsedRealtime() < deadline) { "decode timeout" }
                if (!inputDone) {
                    val input = media.dequeueInputBuffer(10_000L)
                    if (input >= 0) {
                        val buf = media.getInputBuffer(input) ?: error("no buffer")
                        buf.clear()
                        val count = extractor.readSampleData(buf, 0)
                        if (count < 0) {
                            media.queueInputBuffer(input, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            inputDone = true
                        } else {
                            media.queueInputBuffer(input, 0, count, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                    }
                }
                val index = media.dequeueOutputBuffer(info, 10_000L)
                if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    val f = media.outputFormat
                    rate = f.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                    channels = f.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                    if (f.containsKey(MediaFormat.KEY_PCM_ENCODING))
                        check(f.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_16BIT)
                    check(channels in 1..2 && rate in 8000..48000)
                } else if (index >= 0) {
                    try {
                        val buf = media.getOutputBuffer(index) ?: error("no output")
                        buf.position(info.offset)
                        buf.limit(info.offset + info.size)
                        val bytes = ByteArray(info.size)
                        buf.get(bytes)
                        check(output.size() + bytes.size <= 12_000_000) { "recording too long" }
                        output.write(bytes)
                        outputDone = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
                    } finally { media.releaseOutputBuffer(index, false) }
                }
            }
            check(output.size() > 0)
            return Pcm(output.toByteArray(), rate, channels)
        } finally {
            if (started) try { codec?.stop() } catch (_: Exception) { }
            try { codec?.release() } catch (_: Exception) { }
            extractor.release()
        }
    }

    @android.annotation.TargetApi(33)
    private fun recognizeRecording(token: Any, pcm: Pcm) {
        try {
            val pipe = ParcelFileDescriptor.createPipe()
            conversionRead = pipe[0]
            conversionWrite = pipe[1]
            val speech = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
            recognizer = speech
            val parts = mutableListOf<String>()
            val input = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "tr-TR")
                putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE, pipe[0])
                putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_ENCODING, AudioFormat.ENCODING_PCM_16BIT)
                putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_CHANNEL_COUNT, pcm.channels)
                putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_SAMPLING_RATE, pcm.rate)
                putExtra(RecognizerIntent.EXTRA_SEGMENTED_SESSION, RecognizerIntent.EXTRA_AUDIO_SOURCE)
            }
            speech.setRecognitionListener(object : RecognitionListener {
                override fun onReadyForSpeech(params: Bundle?) {}
                override fun onBeginningOfSpeech() {}
                override fun onRmsChanged(rmsdB: Float) {}
                override fun onBufferReceived(buffer: ByteArray?) {}
                override fun onEndOfSpeech() {}
                override fun onPartialResults(partialResults: Bundle?) {}
                override fun onEvent(eventType: Int, params: Bundle?) {}
                override fun onSegmentResults(segmentResults: Bundle) {
                    if (conversionToken !== token) return
                    val text = segmentResults.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()?.trim()
                    if (!text.isNullOrEmpty()) parts.add(text)
                }
                override fun onEndOfSegmentedSession() {
                    if (conversionToken !== token) return
                    val text = parts.joinToString(" ").trim()
                    if (text.isEmpty()) failTranscription("Konuşma algılanmadı. Ses notunuz korundu.")
                    else {
                        clearTranscription()
                        channel.invokeMethod("transcriptionResult", text)
                    }
                }
                override fun onResults(results: Bundle?) {
                    if (conversionToken === token) failTranscription("Cihaz kayıt dosyasından tanımayı desteklemiyor. Metni elle düzenleyebilirsiniz.")
                }
                override fun onError(error: Int) {
                    if (conversionToken === token) failTranscription("Türkçe çevrimdışı kayıt tanıması tamamlanamadı. Ses notunuz korundu.")
                }
            })
            speech.startListening(input)
            // Retain only the service's duplicated read end; write off the UI thread.
            val writer = pipe[1]
            decoder.submit {
                try { ParcelFileDescriptor.AutoCloseOutputStream(writer).use { it.write(pcm.bytes) } }
                catch (_: Exception) {
                    main.post { if (conversionToken === token) failTranscription("Cihaz kayıt dosyasını işleyemedi.") }
                }
            }
        } catch (_: Exception) {
            if (conversionToken === token) failTranscription("Çevrimdışı kayıt tanıması başlatılamadı.")
        }
    }

    private fun failTranscription(message: String) {
        clearTranscription()
        channel.invokeMethod("transcriptionFailed", message)
    }

    private fun clearTranscription() {
        if (conversionToken == null) return
        conversionToken = null
        conversionTimeout?.let { main.removeCallbacks(it) }
        conversionTimeout = null
        cancelDictation()
        try { conversionRead?.close() } catch (_: Exception) { }
        try { conversionWrite?.close() } catch (_: Exception) { }
        conversionRead = null
        conversionWrite = null
    }

    private fun play(raw: String?, reply: MethodChannel.Result) {
        val file = privateAudio(raw)
        if (file == null || recorder != null || recognizer != null || conversionToken != null) {
            reply.error("playback_failed", "Ses kaydı açılamadı.", null)
            return
        }
        try {
            if (playerPath == file.path && player != null) {
                player?.start()
            } else {
                stopPlayback()
                val media = MediaPlayer()
                player = media
                playerPath = file.path
                media.setAudioAttributes(AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build())
                media.setOnCompletionListener { if (player === it) { stopPlayback(); channel.invokeMethod("playbackEnded", null) } }
                media.setOnErrorListener { source, _, _ ->
                    if (player === source) { stopPlayback(); channel.invokeMethod("playbackFailed", null) }
                    true
                }
                media.setDataSource(file.path)
                media.prepare()
                media.start()
            }
            reply.success(null)
        } catch (_: Exception) {
            stopPlayback()
            reply.error("playback_failed", "Ses kaydı oynatılamadı.", null)
        }
    }

    private fun stopPlayback() {
        try { player?.release() } catch (_: Exception) { }
        player = null
        playerPath = null
    }

    fun onResume() {
        foreground = true
        if (permissionAccepted) {
            permissionAccepted = false
            val reply = permissionReply
            permissionReply = null
            if (reply != null) startMicrophone(reply, permissionForDictation)
        }
    }

    fun onPause() {
        foreground = false
        if (conversionToken != null) {
            clearTranscription()
            channel.invokeMethod("transcriptionCancelled", null)
        }
        if (recognizer != null) {
            cancelDictation()
            channel.invokeMethod("dictationCancelled", null)
        }
        if (recorder != null) sendStopped()
        if (player != null) {
            stopPlayback()
            channel.invokeMethod("playbackEnded", null)
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        clearTranscription()
        decoder.shutdownNow()
        cancelDictation()
        cancelRecording()
        stopPlayback()
        permissionReply?.error("recording_interrupted", "Ses kaydı başlatılamadı.", null)
        permissionReply = null
    }

    companion object {
        private const val REQUEST_MICROPHONE = 6209
    }
}
