package com.naveen.chillara

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.view.WindowManager
import com.naveen.chillara.capture.Bridge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Hosts Flutter and the few Android things it needs: files chosen by the user. */
class MainActivity : FlutterFragmentActivity() {
    private val work = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var waiting: MethodChannel.Result? = null
    private var toSave: ByteArray? = null
    private var capture: Bridge? = null
    private val recorder by lazy { Recorder(this) }
    private var toRecord: MethodChannel.Result? = null
    private var native: MethodChannel? = null

    /** What a notification, widget, shortcut or share asked for, until Flutter reads it. */
    private var wish: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // After a rotation or a restart from recents the old wish must not repeat.
        val again = savedInstanceState != null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!again) wish = wishOf(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onStart() {
        super.onStart()
        capture?.visible(true)
    }

    override fun onStop() {
        capture?.visible(false)
        // The microphone never stays open behind another app.
        work.execute { recorder.stop() }
        super.onStop()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        wish = wishOf(intent) ?: return
        native?.invokeMethod("wish", null)
    }

    private fun wishOf(i: Intent): Map<String, String>? = i.getStringExtra("go")?.let { mapOf("go" to it) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        native = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chillara/native").also { it.setMethodCallHandler(::onCall) }
        capture = Bridge(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        capture?.close()
        capture = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        if (capture?.onPermissions(code, grants) == true) return
        if (code == MIC) {
            val r = toRecord ?: return
            toRecord = null
            if (grants.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED) background(r) { recorder.start() } else r.success(false)
            return
        }
        super.onRequestPermissionsResult(code, permissions, grants)
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "secure" -> {
                // Hides the app in the recents list while the lock is on.
                if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                result.success(null)
            }
            "wish" -> {
                result.success(wish)
                wish = null
            }
            "open" -> {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                result.success(null)
            }
            "cleanPhoto" -> background(result) { Photos.clean(this, call.arguments as String) }
            "forgetPhoto" -> background(result) { Photos.forget(this, call.arguments as String) }
            "record" -> {
                if (checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) == android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    background(result) { recorder.start() }
                } else {
                    toRecord?.success(false)
                    toRecord = result
                    requestPermissions(arrayOf(android.Manifest.permission.RECORD_AUDIO), MIC)
                }
            }
            "loudness" -> background(result) { recorder.loudness() }
            "recorded" -> background(result) { recorder.stop() }
            "pickFolder" -> ask(result, FOLDER, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE))
            "pickFile" -> ask(result, OPEN, Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*"))
            "saveAs" -> {
                toSave = call.argument("bytes")
                ask(result, SAVE, Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(call.argument("mime")).putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")))
            }
            "backupTo" -> background(result) {
                Backups.write(this, Uri.parse(call.argument("folder")), call.argument("name")!!, call.argument("bytes")!!, call.argument("keep")!!)
            }
            else -> result.notImplemented()
        }
    }

    private fun background(result: MethodChannel.Result, job: () -> Any?) = work.execute {
        try {
            // Flutter cannot carry Kotlin's Unit.
            val value = job().takeIf { it != Unit }
            main.post { result.success(value) }
        } catch (e: Exception) {
            main.post { result.error("failed", e.javaClass.simpleName, null) }
        }
    }

    @Suppress("DEPRECATION")
    private fun ask(result: MethodChannel.Result, code: Int, intent: Intent) {
        waiting?.success(null)
        waiting = result
        try {
            startActivityForResult(intent, code)
        } catch (e: Exception) {
            waiting = null
            result.error("failed", e.javaClass.simpleName, null)
        }
    }

    @Deprecated("The replacement needs a registered launcher per request")
    override fun onActivityResult(code: Int, status: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(code, status, data)
        if (code !in setOf(FOLDER, OPEN, SAVE)) return
        val result = waiting ?: return
        waiting = null
        val uri = data?.data
        if (status != Activity.RESULT_OK || uri == null) {
            toSave = null
            return result.success(null)
        }
        when (code) {
            FOLDER -> {
                contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
                val name = DocumentsContract.getTreeDocumentId(uri).substringAfterLast(':').substringAfterLast('/')
                result.success(mapOf("uri" to uri.toString(), "name" to name))
            }
            OPEN -> background(result) { contentResolver.openInputStream(uri)!!.use { it.readBytes() } }
            SAVE -> {
                val bytes = toSave!!
                toSave = null
                background(result) {
                    contentResolver.openOutputStream(uri, "wt")!!.use { it.write(bytes) }
                    true
                }
            }
        }
    }

    private companion object {
        const val FOLDER = 7101
        const val OPEN = 7102
        const val SAVE = 7103
        const val MIC = 7104
    }
}
