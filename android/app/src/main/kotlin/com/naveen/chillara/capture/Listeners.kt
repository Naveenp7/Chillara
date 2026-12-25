package com.naveen.chillara.capture

import android.app.Notification
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/** Hears notifications, but looks only at the payment apps the user chose. */
class PaymentListener : NotificationListenerService() {
    override fun onNotificationPosted(n: StatusBarNotification) {
        val hints = Inbox.hints(this)
        if (!hints.on || n.packageName !in hints.apps) return
        if (n.notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        val x = n.notification.extras
        val title = x.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val body = (x.getCharSequence(Notification.EXTRA_BIG_TEXT) ?: x.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()
        // The title often holds half of the sentence ("Anil paid you").
        val text = if (body.startsWith(title)) body else listOf(title, body).filter(String::isNotEmpty).joinToString("\n")
        Capture.take(applicationContext, Message(false, n.packageName, text, n.postTime))
    }

    override fun onListenerConnected() {
        Inbox.prefs(this).edit().putBoolean("connected", true).apply()
        com.naveen.chillara.outside.Widgets.soon(applicationContext)
    }

    override fun onListenerDisconnected() {
        Inbox.prefs(this).edit().putBoolean("connected", false).apply()
        com.naveen.chillara.outside.Widgets.soon(applicationContext)
        requestRebind(ComponentName(this, PaymentListener::class.java))
    }
}

/** New bank messages only. Everything from ordinary numbers is ignored by the parser. */
class SmsReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        val hints = Inbox.hints(c)
        if (!hints.on || !hints.smsOn) return
        val parts = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        val app = c.applicationContext
        // Long messages arrive in pieces from the same sender.
        val whole = parts.groupBy { it.displayOriginatingAddress.orEmpty() }
        val pending = goAsync()
        var left = whole.size
        if (left == 0) return pending.finish()
        for ((sender, list) in whole) {
            Capture.take(app, Message(true, sender, list.joinToString("") { it.displayMessageBody.orEmpty() }, System.currentTimeMillis())) {
                if (--left == 0) pending.finish()
            }
        }
    }
}
