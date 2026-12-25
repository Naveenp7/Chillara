package com.naveen.chillara.capture

import android.Manifest
import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.provider.Telephony
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/** Capture, as Flutter sees it. */
class Bridge(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "chillara/capture")
    private val main = Handler(Looper.getMainLooper())
    private var asking: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(::onCall)
    }

    /** Only an app on screen answers for itself; in the background a notification asks. */
    fun visible(on: Boolean) {
        Capture.onArrived = if (on) ({ main.post { channel.invokeMethod("arrived", null) } }) else null
    }

    fun close() {
        Capture.onArrived = null
        channel.setMethodCallHandler(null)
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status())
            "sources" -> result.success(sources())
            "hints" -> background(result) {
                Inbox.setHints(activity, call.arguments as String)
                com.naveen.chillara.outside.Widgets.refresh(activity)
            }
            "waiting" -> background(result) { Inbox.use(activity) { p -> JSONArray(p.waiting().map(Entry::toJson)).toString() } }
            "took" -> background(result) {
                @Suppress("UNCHECKED_CAST") val ids = (call.arguments as List<String>).toSet()
                Inbox.use(activity) { it.took(ids) }
                ids.forEach { Ask.hide(activity, it) }
            }
            "unknown" -> background(result) { JSONArray(Inbox.unknown(activity)).toString() }
            "clearUnknown" -> background(result) { Inbox.clearUnknown(activity) }
            "importSms" -> background(result) { importSms(call.argument<Int>("days")!!) }
            "open" -> result.success(open(call.arguments as String))
            "ask" -> {
                asking?.success(false)
                asking = result
                @Suppress("UNCHECKED_CAST") activity.requestPermissions((call.arguments as List<String>).map { "android.permission.$it" }.toTypedArray(), REQUEST)
            }
            "rebind" -> {
                android.service.notification.NotificationListenerService.requestRebind(listener())
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun onPermissions(code: Int, grants: IntArray): Boolean {
        if (code != REQUEST) return false
        asking?.success(grants.isNotEmpty() && grants.any { it == PackageManager.PERMISSION_GRANTED })
        asking = null
        return true
    }

    private fun background(result: MethodChannel.Result, job: () -> Any?) = Thread {
        try {
            val v = job().takeIf { it !is Unit }
            main.post { result.success(v) }
        } catch (e: Exception) {
            main.post { result.error("failed", e.javaClass.simpleName, null) }
        }
    }.start()

    private fun listener() = ComponentName(activity, PaymentListener::class.java)
    private fun has(p: String) = activity.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED

    private fun status(): Map<String, Any> {
        val on = Settings.Secure.getString(activity.contentResolver, "enabled_notification_listeners").orEmpty()
            .split(':').any { ComponentName.unflattenFromString(it) == listener() }
        return mapOf(
            "listener" to on,
            "sms" to has(Manifest.permission.RECEIVE_SMS),
            "readSms" to has(Manifest.permission.READ_SMS),
            "notify" to activity.getSystemService(android.app.NotificationManager::class.java).areNotificationsEnabled(),
            "location" to Whereabouts.allowed(activity),
            "always" to Whereabouts.always(activity),
            "battery" to activity.getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(activity.packageName),
            "lastSignal" to Inbox.prefs(activity).getLong("lastSignal", 0),
        )
    }

    /** Payment apps from the pattern file that are installed here. */
    private fun sources(): List<Map<String, String>> = Capture.parser(activity).apps.mapNotNull { (pkg, name) ->
        try {
            activity.packageManager.getPackageInfo(pkg, 0)
            mapOf("package" to pkg, "name" to name)
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    private fun open(what: String): Boolean {
        val pkg = Uri.parse("package:${activity.packageName}")
        val intents = when (what) {
            "listener" -> listOf(
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS).putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME, listener().flattenToString()),
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS),
            )
            "battery" -> listOf(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            "notify" -> listOf(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName))
            else -> listOf(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg))
        }
        for (i in intents) {
            try {
                activity.startActivity(i)
                return true
            } catch (_: Exception) {
            }
        }
        return false
    }

    /** Reads old bank messages once. Everything else is skipped without being kept. */
    private fun importSms(days: Int): Int {
        val since = System.currentTimeMillis() - days * 86_400_000L
        val parser = Capture.parser(activity)
        val hints = Inbox.hints(activity)
        val found = mutableListOf<Payment>()
        activity.contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI, arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            "${Telephony.Sms.DATE} > ?", arrayOf("$since"), "${Telephony.Sms.DATE} ASC",
        )?.use {
            while (it.moveToNext()) {
                val sender = it.getString(0) ?: continue
                if (parser.bankOf(sender) == null) continue
                (parser.parse(Message(true, sender, it.getString(1).orEmpty(), it.getLong(2))) as? Outcome.Paid)?.let { p -> found += p.payment }
            }
        }
        return Inbox.use(activity) { pile ->
            found.count { p ->
                // The same message gives the same id, so importing twice changes nothing.
                val id = "sms-" + java.util.UUID.nameUUIDFromBytes("${p.at}|${p.paise}|${p.ref}|${p.out}".toByteArray())
                val (e, fresh) = pile.add(p, { id }, imported = true)
                if (fresh && p.out) hints.sure(p.payee)?.let { sure -> pile.update(e.id) { x -> x.copy(category = sure) } }
                fresh
            }
        }
    }

    private companion object {
        const val REQUEST = 7201
    }
}
