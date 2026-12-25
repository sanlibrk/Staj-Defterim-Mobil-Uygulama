package com.sanlibrk.stajdefteri

import android.app.Activity
import android.content.Intent
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private data class PendingSave(val file: File, val result: MethodChannel.Result)
    private var pending: PendingSave? = null
    private var voiceNotes: VoiceNotes? = null
    private val io = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        voiceNotes = VoiceNotes(this, MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sanlibrk.stajdefteri/voice"))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sanlibrk.stajdefteri/files")
            .setMethodCallHandler { call, result ->
                if (call.method != "saveDocx") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("BUSY", "Başka bir belge kaydediliyor.", null)
                    return@setMethodCallHandler
                }
                val rawPath = call.argument<String>("path")
                val file = try {
                    rawPath?.let { File(it).canonicalFile }
                } catch (_: Exception) {
                    null
                }
                val root = File(cacheDir, "StajDefteriExports").canonicalPath + File.separator
                if (file == null || !file.path.startsWith(root) || !FILE_NAME.matches(file.name) || !file.isFile) {
                    result.error("INVALID_FILE", "Word belgesi bulunamadı.", null)
                    return@setMethodCallHandler
                }
                pending = PendingSave(file, result)
                try {
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = DOCX_MIME
                        putExtra(Intent.EXTRA_TITLE, file.name)
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, SAVE_CODE)
                } catch (_: Exception) {
                    pending = null
                    result.error("NO_PICKER", "Android dosya seçicisi açılamadı.", null)
                }
            }
    }

    @Deprecated("FlutterActivity routes plugin results through this callback.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SAVE_CODE) return
        val save = pending ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            save.result.success(false)
            return
        }
        io.execute {
            val success = try {
                val output = contentResolver.openOutputStream(uri, "w")
                    ?: throw IllegalStateException("Output unavailable")
                output.use { destination -> save.file.inputStream().use { it.copyTo(destination) } }
                true
            } catch (_: Exception) {
                // ACTION_CREATE_DOCUMENT created a new destination; don't leave a partial copy.
                try { DocumentsContract.deleteDocument(contentResolver, uri) } catch (_: Exception) { }
                false
            }
            runOnUiThread {
                pending = null
                if (success) save.result.success(true)
                else save.result.error("COPY_FAILED", "Word belgesi hedefe yazılamadı.", null)
            }
        }
    }

    override fun onResume() {
        super.onResume()
        voiceNotes?.onResume()
    }

    override fun onPause() {
        voiceNotes?.onPause()
        super.onPause()
    }

    @Deprecated("FlutterActivity routes plugin permissions through this callback.")
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        @Suppress("DEPRECATION")
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        voiceNotes?.onRequestPermissionsResult(requestCode, grantResults)
    }

    override fun onDestroy() {
        voiceNotes?.dispose()
        voiceNotes = null
        io.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val SAVE_CODE = 6208
        private val FILE_NAME = Regex("""Staj Defteri(?: - [0-9]{4}-[0-9]{2}-[0-9]{2})?\.docx""")
        private const val DOCX_MIME = "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    }
}
