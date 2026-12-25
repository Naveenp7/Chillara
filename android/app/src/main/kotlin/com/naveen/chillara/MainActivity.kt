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
import com.naveen.chillara.outside.Outside
import com.naveen.chillara.outside.Reminders
import com.naveen.chillara.outside.Widgets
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
    private var film: Film? = null
    private val sounds = lazy { Sounds(this) }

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

    private fun wishOf(i: Intent): Map<String, String>? {
        if (i.action == Intent.ACTION_SEND) return sharedWith(i)
        val go = i.getStringExtra("go") ?: return null
        return buildMap {
            put("go", go)
            i.getStringExtra("cat")?.let { put("cat", it) }
        }
    }

    /** Text or a picture from another app's Share menu. */
    private fun sharedWith(i: Intent): Map<String, String>? {
        if (i.type?.startsWith("image/") == true) {
            @Suppress("DEPRECATION") val uri = i.getParcelableExtra<Uri>(Intent.EXTRA_STREAM) ?: return null
            // Never our own files: another app must not point us at them.
            if (uri.scheme != "content" || uri.authority.orEmpty().startsWith(packageName)) return null
            work.execute {
                try {
                    val to = java.io.File.createTempFile("shared", ".img", cacheDir)
                    contentResolver.openInputStream(uri)!!.use { from -> to.outputStream().use { from.copyTo(it) } }
                    main.post {
                        wish = mapOf("go" to "image", "path" to to.path)
                        native?.invokeMethod("wish", null)
                    }
                } catch (e: Exception) {
                    main.post {
                        wish = mapOf("go" to "unread")
                        native?.invokeMethod("wish", null)
                    }
                }
            }
            return null
        }
        val text = i.getStringExtra(Intent.EXTRA_TEXT)?.take(2000) ?: return null
        return mapOf("go" to "text", "text" to text)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        native = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chillara/native").also { it.setMethodCallHandler(::onCall) }
        capture = Bridge(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chillara/sound").setMethodCallHandler { call, result ->
            sounds.value.play(call.arguments as String)
            result.success(null)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        capture?.close()
        if (sounds.isInitialized()) sounds.value.close()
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
            "widgetsShown" -> background(result) { Widgets.shown(this).toList() }
            "pinWidget" -> result.success(Widgets.pin(this, call.arguments as String))
            "publish" -> background(result) {
                Outside.save(this, call.argument("json")!!, call.argument<Map<String, ByteArray>>("pictures")!!)
                Reminders.arm(this)
                Widgets.refresh(this)
            }
            "pickFolder" -> ask(result, FOLDER, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE))
            "pickFile" -> ask(result, OPEN, Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*"))
            "saveAs" -> {
                toSave = call.argument("bytes")
                ask(result, SAVE, Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(call.argument("mime")).putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")))
            }
            "playing" -> {
                val v = window.decorView
                // Android gives an app at most 200 dp of each edge.
                val half = (100 * resources.displayMetrics.density).toInt()
                v.systemGestureExclusionRects = if (call.arguments == true) listOf(android.graphics.Rect(0, v.height / 2 - half, v.width, v.height / 2 + half)) else emptyList()
                result.success(null)
            }
            "savePicture" -> background(result) { Gallery.picture(this, call.argument("name")!!, call.argument("png")!!) }
            "filmStart" -> background(result) {
                film?.close()
                film = Film(this, call.argument("width")!!, call.argument("height")!!, call.argument("fps")!!)
            }
            "filmFrame" -> background(result) { film!!.frame(call.arguments as ByteArray) }
            "filmEnd" -> background(result) {
                val f = film
                film = null
                if (call.argument<Boolean>("keep") == true) f!!.save(call.argument("name")!!) else f?.close()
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
