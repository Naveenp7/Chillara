package com.naveen.chillara.capture

import android.content.Context
import android.util.Log
import java.util.Calendar
import java.util.concurrent.Executors

/** The one road from a message to the inbox. */
object Capture {
    private val work = Executors.newSingleThreadExecutor()
    @Volatile private var parser: Parser? = null

    /** Set while the app is on screen, so new payments show at once. */
    @Volatile var onArrived: (() -> Unit)? = null

    fun parser(c: Context): Parser = parser ?: Parser(
        c.assets.open("flutter_assets/assets/patterns/upi.json").use { it.readBytes().decodeToString() },
    ).also { parser = it }

    fun later(job: () -> Unit) = work.execute {
        try {
            job()
        } catch (e: Exception) {
            // The class name only: a message could contain payment text.
            Log.w("Chillara", "capture: ${e.javaClass.simpleName}")
        }
    }

    fun take(c: Context, m: Message, done: () -> Unit = {}) = later {
        try {
            when (val o = parser(c).parse(m)) {
                is Outcome.Paid -> paid(c, o.payment)
                is Outcome.Unknown -> Inbox.addUnknown(c, parser(c).bankOf(m.sender)?.name ?: parser(c).apps[m.sender].orEmpty(), o.masked)
                is Outcome.Dropped -> Unit
            }
        } finally {
            done()
        }
    }

    private fun paid(c: Context, p: Payment) {
        val hints = Inbox.hints(c)
        Inbox.prefs(c).edit().putLong("lastSignal", System.currentTimeMillis()).apply()
        val (entry, fresh) = Inbox.use(c) { pile ->
            val (e, fresh) = pile.add(p, Inbox::newId)
            val sure = if (p.out && p.kind == Payment.Kind.NORMAL && e.category == null) hints.sure(e.payment.payee) else null
            (if (sure == null) e else pile.update(e.id) { it.copy(category = sure) }!!) to fresh
        }
        if (fresh && hints.place && !entry.payment.online) Whereabouts.now(c) { at ->
            Inbox.use(c) { pile -> pile.update(entry.id) { it.copy(lat = at.latitude, lng = at.longitude, accuracy = at.accuracy.toDouble()) } }
            onArrived?.invoke()
        }
        // The app itself asks when it is open; otherwise a small notification does.
        val open = onArrived
        if (open != null) open() else if (fresh && hints.notify && entry.category == null) Ask.show(c, entry, hints)
        if (!fresh && entry.category != null) Ask.hide(c, entry.id)
        com.naveen.chillara.outside.Widgets.refresh(c)
    }

    fun hour(at: Long): Int = Calendar.getInstance().apply { timeInMillis = at }.get(Calendar.HOUR_OF_DAY)
}
