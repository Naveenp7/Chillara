package com.naveen.chillara.outside

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.naveen.chillara.MainActivity
import com.naveen.chillara.R
import com.naveen.chillara.capture.Ask
import com.naveen.chillara.capture.Capture
import com.naveen.chillara.capture.Inbox
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.temporal.ChronoUnit
import org.json.JSONObject

/** One planned message. The app decides what to say and when; this only waits. */
data class Planned(val at: LocalDateTime, val channel: String, val title: String, val text: String, val go: String, val name: String? = null, val due: LocalDate? = null) {
    /** True on the day it is shown, however late that is. */
    fun title(today: LocalDate): String = when (val n = due?.let { ChronoUnit.DAYS.between(today, it) }) {
        null -> title
        0L -> "$name today"
        1L -> "$name tomorrow"
        else -> "$name in $n days"
    }

    companion object {
        fun of(o: JSONObject) = Planned(
            LocalDate.ofEpochDay(o.getLong("day")).atStartOfDay().plusMinutes(o.getLong("minute")),
            o.getString("channel"), o.getString("title"), o.getString("text"), o.getString("go"),
            if (o.has("name")) o.getString("name") else null, if (o.has("due")) LocalDate.ofEpochDay(o.getLong("due")) else null,
        )
    }
}

object Quiet {
    fun at(t: LocalDateTime) = t.hour >= 22 || t.hour < 8

    /** Those due between the last look and now, still worth saying. */
    fun ready(all: List<Planned>, since: LocalDateTime, now: LocalDateTime): List<Planned> =
        if (at(now)) emptyList() else all.filter { it.at > since && it.at <= now && (it.at.toLocalDate() == now.toLocalDate() || it.channel == "due" && it.at.plusDays(1) > now) }

    /** When to wake next. A message held back by the night waits for 8 am. */
    fun next(all: List<Planned>, since: LocalDateTime, now: LocalDateTime): LocalDateTime? {
        val held = at(now) && all.any { it.at > since && it.at <= now && it.channel == "due" }
        val morning = (if (now.hour < 8) now.toLocalDate() else now.toLocalDate().plusDays(1)).atTime(8, 0)
        return listOfNotNull(all.map { it.at }.filter { it > now }.minOrNull(), morning.takeIf { held }).minOrNull()
    }
}

object Reminders {
    private val names = mapOf("tuck" to "Evening tuck-in", "due" to "EMIs and bills", "payday" to "Payday", "episode" to "Weekly Episode")

    private fun plan(c: Context): List<Planned> = Outside.facts(c).optJSONArray("reminders")?.let { a -> (0 until a.length()).map { Planned.of(a.getJSONObject(it)) } }.orEmpty()

    private fun since(c: Context): LocalDateTime = LocalDateTime.parse(Inbox.prefs(c).getString("reminded", null) ?: LocalDateTime.now().toString())
    private fun looked(c: Context, t: LocalDateTime) = Inbox.prefs(c).edit().putString("reminded", t.toString()).apply()

    private fun alarm(c: Context) = PendingIntent.getBroadcast(c, 0, Intent(c, AlarmReceiver::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    /** After the app changed the plan. What was planned earlier today was seen in the app. */
    fun arm(c: Context) {
        looked(c, LocalDateTime.now())
        set(c, plan(c))
    }

    private fun set(c: Context, all: List<Planned>) {
        val manager = c.getSystemService(AlarmManager::class.java)
        val at = Quiet.next(all, since(c), LocalDateTime.now()) ?: return manager.cancel(alarm(c))
        // A few minutes late is fine, so no exact-alarm permission is needed.
        manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli(), alarm(c))
    }

    /** On an alarm, a restart or a clock change. */
    fun look(c: Context) {
        val all = plan(c)
        val now = LocalDateTime.now()
        var from = since(c)
        // The clock was set back.
        if (from > now) from = now.also { looked(c, it) }
        for (r in Quiet.ready(all, from, now)) show(c, r)
        if (!Quiet.at(now)) looked(c, now)
        set(c, all)
    }

    private fun show(c: Context, r: Planned) {
        val m = c.getSystemService(NotificationManager::class.java)
        val hide = Inbox.hints(c).hideAmounts
        m.createNotificationChannel(NotificationChannel(r.channel, names[r.channel], NotificationManager.IMPORTANCE_DEFAULT).apply { setSound(null, null) })
        val tap = PendingIntent.getActivity(
            c, r.channel.hashCode(), Intent(c, MainActivity::class.java).setAction("remind-${r.channel}").putExtra("go", r.go).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        fun base() = Notification.Builder(c, r.channel).setSmallIcon(R.drawable.ic_stat).setColor(0xFFFFB81C.toInt())
        val b = base().setContentTitle(r.title(LocalDate.now())).setContentText(r.text).setContentIntent(tap).setAutoCancel(true)
            .setLargeIcon(Ask.face(c, "chillu"))
            .setVisibility(if (hide) Notification.VISIBILITY_PRIVATE else Notification.VISIBILITY_PUBLIC)
            // Without the amount, which is only ever in the second line.
            .setPublicVersion(base().setContentTitle(if (r.channel == "due") "A bill is due soon" else r.title).build())
        try {
            m.notify(r.channel, (r.name ?: r.channel).hashCode(), b.build())
        } catch (_: SecurityException) {
            // Notifications are off.
        }
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) = lookLater(c)
}

/** After a restart, an update, or a changed clock. */
class WakeReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) = lookLater(c)
}

private fun BroadcastReceiver.lookLater(c: Context) {
    val app = c.applicationContext
    val pending = goAsync()
    Capture.later {
        try {
            Reminders.look(app)
            Widgets.refresh(app)
        } finally {
            pending.finish()
        }
    }
}
