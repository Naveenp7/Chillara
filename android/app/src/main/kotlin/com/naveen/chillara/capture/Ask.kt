package com.naveen.chillara.capture

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import com.naveen.chillara.MainActivity
import com.naveen.chillara.R

/** "₹180 · Sree Krishna Bakery", with one-tap answers. */
object Ask {
    const val CHANNEL = "captured"

    private fun manager(c: Context) = c.getSystemService(NotificationManager::class.java).also {
        it.createNotificationChannel(
            NotificationChannel(CHANNEL, "Payment captured", NotificationManager.IMPORTANCE_DEFAULT).apply { setSound(null, null) },
        )
    }

    fun face(c: Context, sprite: String): Bitmap? = try {
        c.assets.open("flutter_assets/assets/atlases/${sprite}_face.webp").use(BitmapFactory::decodeStream)
    } catch (_: java.io.IOException) {
        null
    }

    fun show(c: Context, e: Entry, h: Hints) {
        val p = e.payment
        val who = p.payee.ifEmpty { p.bank }
        val title = (if (p.out) "" else "+") + rupees(p.paise) + if (who.isEmpty()) "" else " · $who"
        val guesses = if (p.out) h.guesses(p.payee, Capture.hour(p.at)) else emptyList()
        val b = Notification.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat)
            .setColor(0xFFFFB81C.toInt())
            .setContentTitle(title)
            .setContentText(if (p.out) "Who ate this?" else "Income or money returned?")
            .setContentIntent(open(c, e.id))
            .setAutoCancel(true)
            .setWhen(p.at).setShowWhen(true)
            .setVisibility(if (h.hideAmounts) Notification.VISIBILITY_PRIVATE else Notification.VISIBILITY_PUBLIC)
            .setPublicVersion(
                Notification.Builder(c, CHANNEL).setSmallIcon(R.drawable.ic_stat).setColor(0xFFFFB81C.toInt()).setContentTitle("A payment for your creatures").build(),
            )
        guesses.firstOrNull()?.let { g -> face(c, g.sprite)?.let(b::setLargeIcon) } ?: face(c, "chillu")?.let(b::setLargeIcon)
        if (p.out) {
            for (g in guesses) b.addAction(button(c, e.id, g.name, "cat:${g.id}"))
        } else {
            b.addAction(button(c, e.id, "Income", "income"))
        }
        b.addAction(Notification.Action.Builder(null as Icon?, "Other", open(c, e.id)).build())
        try {
            manager(c).notify(e.id, 1, b.build())
        } catch (_: SecurityException) {
            // Notifications are off. The payment is safe in the inbox.
        }
    }

    fun hide(c: Context, id: String) = manager(c).cancel(id, 1)

    private fun button(c: Context, id: String, text: String, answer: String) = Notification.Action.Builder(
        null as Icon?, text,
        PendingIntent.getBroadcast(
            c, (id + answer).hashCode(), Intent(c, AnswerReceiver::class.java).setAction("answer").putExtra("id", id).putExtra("answer", answer),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        ),
    ).setAuthenticationRequired(false).build()

    private fun open(c: Context, id: String) = PendingIntent.getActivity(
        c, id.hashCode(), Intent(c, MainActivity::class.java).setAction("eggs").putExtra("go", "eggs").addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** Indian grouping: last three digits, then pairs. */
    fun rupees(paise: Long): String {
        val s = (paise / 100).toString()
        val head = s.dropLast(3)
        val grouped = if (head.isEmpty()) s else head.reversed().chunked(2).joinToString(",").reversed() + "," + s.takeLast(3)
        return "₹$grouped" + if (paise % 100 == 0L) "" else ".%02d".format(paise % 100)
    }
}

/** A tap on a notification button. Works with the app closed. */
class AnswerReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val id = i.getStringExtra("id") ?: return
        val answer = i.getStringExtra("answer") ?: return
        val app = c.applicationContext
        val pending = goAsync()
        Capture.later {
            try {
                Inbox.use(app) { pile ->
                    pile.update(id) { e -> if (answer.startsWith("cat:")) e.copy(category = answer.drop(4).toInt()) else e.copy(type = answer) }
                }
                Ask.hide(app, id)
                Capture.onArrived?.invoke()
            } finally {
                pending.finish()
            }
        }
    }
}
