package com.sanlibrk.stajdefteri

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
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
import java.util.concurrent.CancellationException
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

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
    private var recorder: MediaRecorder? = null
    private var current: File? = null
    private var startedAt = 0L
    private var player: MediaPlayer? = null
    private var playerPath: String? = null
    private val speechWorker = Executors.newSingleThreadExecutor()
    private var savedSpeechJob: AtomicBoolean? = null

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
            "transcribeSaved" -> transcribeSaved(call.argument<String>("path"), result)
            "cancelSavedTranscription" -> {
                savedSpeechJob?.set(true)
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
        if (recorder != null || recognizer != null || permissionReply != null || savedSpeechJob != null) {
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
            reply.success(null)
        } catch (_: Exception) {
            cancelRecording()
            reply.error("recording_failed", "Mikrofon kullanılamıyor veya kayıt başlatılamadı.", null)
        }
    }

    private fun finishRecording(): Map<String, Any>? {
        val media = recorder ?: return null
        val file = current
        val duration = SystemClock.elapsedRealtime() - startedAt
        recorder = null
        current = null
        var valid = false
        try {
            media.stop()
            valid = duration >= 300 && file?.isFile == true && file.length() > 8
        } catch (_: Exception) { /* MediaRecorder may throw for too short a capture. */ }
        finally { try { media.release() } catch (_: Exception) { } }
        if (!valid || file == null) {
            file?.delete()
            return null
        }
        return mapOf("path" to file.absolutePath, "durationMs" to duration)
    }

    private fun cancelRecording() {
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

    private fun readableAudio(raw: String?): File? {
        val file = try { raw?.let { File(it).canonicalFile } } catch (_: Exception) { null }
        return try {
            val roots = listOf(buffer, File(activity.filesDir, "journal/audio"), File(activity.filesDir, "journal/picker-draft"))
            file?.takeIf { candidate -> candidate.extension == "m4a" && candidate.isFile &&
                roots.any { candidate.path.startsWith(it.canonicalPath + File.separator) } }
        } catch (_: Exception) { null }
    }

    private fun transcribeSaved(raw: String?, reply: MethodChannel.Result) {
        val file = readableAudio(raw)
        if (file == null) {
            reply.error("saved_speech_missing", "Ses dosyası açılamadı.", null)
            return
        }
        if (!foreground || recorder != null || recognizer != null || permissionReply != null || savedSpeechJob != null) {
            reply.error("saved_speech_busy", "Önce devam eden ses işlemini bitirin.", null)
            return
        }
        stopPlayback()
        val cancel = AtomicBoolean(false)
        savedSpeechJob = cancel
        speechWorker.execute {
            try {
                val text = SavedSpeech(activity.applicationContext).transcribe(file, cancel)
                activity.runOnUiThread {
                    savedSpeechJob = null
                    if (cancel.get()) reply.error("saved_speech_cancelled", "Dönüştürme iptal edildi.", null)
                    else if (text.isEmpty()) reply.error("saved_speech_empty", "Kayıtta konuşma algılanmadı. Ses kaydınız korunuyor.", null)
                    else reply.success(text)
                }
            } catch (_: CancellationException) {
                activity.runOnUiThread {
                    savedSpeechJob = null
                    reply.error("saved_speech_cancelled", "Dönüştürme iptal edildi.", null)
                }
            } catch (_: SavedSpeech.RecordingTooLong) {
                activity.runOnUiThread {
                    savedSpeechJob = null
                    reply.error("saved_speech_long", "Çevrim dışı dönüştürme 45 dakikaya kadar ses kayıtlarını destekler. Ses kaydınız korunuyor.", null)
                }
            } catch (_: Exception) {
                activity.runOnUiThread {
                    savedSpeechJob = null
                    reply.error("saved_speech_failed", "Ses kaydı çevrim dışı dönüştürülemedi. Ses kaydınız korunuyor.", null)
                }
            } catch (_: LinkageError) {
                activity.runOnUiThread {
                    savedSpeechJob = null
                    reply.error("saved_speech_failed", "Bu cihazda yerel ses dönüştürücüsü açılamadı. Ses kaydınız korunuyor.", null)
                }
            }
        }
    }

    private fun play(raw: String?, reply: MethodChannel.Result) {
        val file = readableAudio(raw)
        if (file == null || recorder != null || recognizer != null || savedSpeechJob != null) {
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
        savedSpeechJob?.set(true)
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
        savedSpeechJob?.set(true)
        speechWorker.shutdownNow()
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
