package com.sanlibrk.stajdefteri

import android.content.Context
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import org.json.JSONObject
import org.vosk.Model
import org.vosk.Recognizer
import java.io.File
import java.io.IOException
import java.nio.ByteOrder
import java.util.concurrent.CancellationException
import java.util.concurrent.atomic.AtomicBoolean
import java.util.zip.ZipInputStream

/** Decode an existing M4A to memory and recognize it locally. No microphone or network. */
internal class SavedSpeech(private val context: Context) {
    private val modelName = "vosk-model-small-tr-0.3"
    private val assetName = "offline-tr-model.zip"

    fun transcribe(audio: File, cancel: AtomicBoolean): String {
        checkActive(cancel)
        val segments = mutableListOf<String>()
        val path = installModel(cancel)
        Model(path.absolutePath).use { model ->
            Recognizer(model, SAMPLE_RATE.toFloat()).use { recognizer ->
                fun append(json: String) {
                    JSONObject(json).optString("text").trim().takeIf { it.isNotEmpty() }?.let(segments::add)
                }
                decode(audio, cancel) { buffer, bytes ->
                    if (recognizer.acceptWaveForm(buffer, bytes)) append(recognizer.result)
                }
                checkActive(cancel)
                append(recognizer.finalResult)
            }
        }
        return segments.joinToString(" ")
    }

    private fun installModel(cancel: AtomicBoolean): File {
        val root = File(context.noBackupFilesDir, "turkce-cevrimdisi")
        val installed = File(root, modelName)
        val ready = File(installed, ".complete")
        if (ready.isFile) return installed
        check(root.isDirectory || root.mkdirs())
        val staged = File(root, "$modelName.staging")
        staged.deleteRecursively()
        check(staged.mkdir())
        try {
            ZipInputStream(context.assets.open(assetName)).use { input ->
                var written = 0L
                val bytes = ByteArray(32 * 1024)
                for (part in generateSequence { input.nextEntry }) {
                    checkActive(cancel)
                    if (part.name == "$modelName/") continue
                    require(part.name.startsWith("$modelName/")) { "Unexpected speech-model entry" }
                    val relative = part.name.removePrefix("$modelName/")
                    val file = File(staged, relative).canonicalFile
                    require(file.path.startsWith(staged.canonicalPath + File.separator))
                    if (part.isDirectory) {
                        check(file.isDirectory || file.mkdirs())
                    } else {
                        check(file.parentFile?.let { it.isDirectory || it.mkdirs() } == true)
                        file.outputStream().use { out ->
                            while (true) {
                                checkActive(cancel)
                                val read = input.read(bytes)
                                if (read < 0) break
                                written += read
                                check(written <= 100L * 1024 * 1024)
                                out.write(bytes, 0, read)
                            }
                        }
                    }
                    input.closeEntry()
                }
            }
            check(File(staged, "final.mdl").isFile)
            File(staged, ".complete").writeText("Vosk TR 0.3")
            if (installed.exists()) check(installed.deleteRecursively())
            check(staged.renameTo(installed))
            return installed
        } finally {
            if (staged.exists()) staged.deleteRecursively()
        }
    }

    private fun decode(audio: File, cancel: AtomicBoolean, consume: (ByteArray, Int) -> Unit) {
        val extractor = MediaExtractor()
        var decoder: MediaCodec? = null
        try {
            extractor.setDataSource(audio.absolutePath)
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: throw IOException("Missing audio track")
            val format = extractor.getTrackFormat(track)
            val durationUs = if (format.containsKey(MediaFormat.KEY_DURATION)) format.getLong(MediaFormat.KEY_DURATION) else 0
            if (durationUs > MAX_DURATION_US) throw RecordingTooLong()
            extractor.selectTrack(track)
            val mime = format.getString(MediaFormat.KEY_MIME) ?: throw IOException("Missing audio MIME")
            val codec = MediaCodec.createDecoderByType(mime)
            decoder = codec
            codec.configure(format, null, null, 0)
            codec.start()
            val info = MediaCodec.BufferInfo()
            var sourceRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            require(sourceRate in SAMPLE_RATE..192000 && channels in 1..8)
            val pcm = ByteArray(8000)
            var bytesOut = 0
            var phase = 0
            var sum = 0L
            var count = 0
            var frameCount = 0L
            var feeding = true
            var drained = false
            var stalled = 0
            while (!drained) {
                checkActive(cancel)
                var progressed = false
                if (feeding) {
                    val slot = codec.dequeueInputBuffer(10_000)
                    if (slot >= 0) {
                        val target = codec.getInputBuffer(slot) ?: throw IOException("Missing decoder input")
                        target.clear()
                        val read = extractor.readSampleData(target, 0)
                        if (read < 0) {
                            codec.queueInputBuffer(slot, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            feeding = false
                        } else {
                            codec.queueInputBuffer(slot, 0, read, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                        progressed = true
                    }
                }
                when (val slot = codec.dequeueOutputBuffer(info, 10_000)) {
                    MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        val output = codec.outputFormat
                        sourceRate = output.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        channels = output.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                        require(sourceRate in SAMPLE_RATE..192000 && channels in 1..8)
                        require(!output.containsKey(MediaFormat.KEY_PCM_ENCODING) ||
                            output.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_16BIT)
                        progressed = true
                    }
                    MediaCodec.INFO_TRY_AGAIN_LATER, MediaCodec.INFO_OUTPUT_BUFFERS_CHANGED -> Unit
                    else -> if (slot >= 0) {
                        try {
                            val output = codec.getOutputBuffer(slot) ?: throw IOException("Missing decoder output")
                            output.position(info.offset)
                            output.limit(info.offset + info.size)
                            output.order(ByteOrder.LITTLE_ENDIAN)
                            while (output.remaining() >= channels * 2) {
                                if (++frameCount > sourceRate * 45L * 60L) throw RecordingTooLong()
                                var frame = 0
                                repeat(channels) { frame += output.short.toInt() }
                                sum += frame / channels
                                count++
                                phase += SAMPLE_RATE
                                if (phase >= sourceRate) {
                                    phase -= sourceRate
                                    val value = (sum / count).toInt()
                                    pcm[bytesOut++] = value.toByte()
                                    pcm[bytesOut++] = (value shr 8).toByte()
                                    sum = 0
                                    count = 0
                                    if (bytesOut == pcm.size) {
                                        checkActive(cancel)
                                        consume(pcm, bytesOut)
                                        bytesOut = 0
                                    }
                                }
                            }
                            drained = (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0
                        } finally {
                            codec.releaseOutputBuffer(slot, false)
                        }
                        progressed = true
                    }
                }
                stalled = if (progressed) 0 else stalled + 1
                if (stalled >= 250) throw IOException("Decoder stalled")
            }
            if (bytesOut > 0) consume(pcm, bytesOut)
        } finally {
            try { decoder?.stop() } catch (_: Exception) { }
            try { decoder?.release() } catch (_: Exception) { }
            extractor.release()
        }
    }

    private fun checkActive(cancel: AtomicBoolean) {
        if (cancel.get() || Thread.currentThread().isInterrupted) throw CancellationException()
    }

    class RecordingTooLong : IOException()
    companion object {
        const val SAMPLE_RATE = 16000
        const val MAX_DURATION_US = 45L * 60 * 1_000_000
    }
}
