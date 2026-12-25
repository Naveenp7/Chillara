package com.naveen.chillara.outside

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.RemoteViews
import com.naveen.chillara.MainActivity
import com.naveen.chillara.R
import com.naveen.chillara.capture.Ask
import com.naveen.chillara.capture.Capture
import com.naveen.chillara.capture.Inbox
import com.naveen.chillara.capture.PaymentListener
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import org.json.JSONObject
import kotlin.math.min
import kotlin.math.roundToInt

/** The four home-screen widgets. Each is one picture with real words painted on it. */
object Widgets {
    private val kinds = mapOf("chillu" to ChilluWidget::class.java, "feed" to FeedWidget::class.java, "map" to MapWidget::class.java, "garage" to GarageWidget::class.java)

    private fun ids(c: Context, kind: String): IntArray = AppWidgetManager.getInstance(c).getAppWidgetIds(ComponentName(c, kinds[kind]!!))

    fun shown(c: Context): Set<String> = kinds.keys.filter { ids(c, it).isNotEmpty() }.toSet()

    /** Asks the launcher to place one. False when it cannot. */
    fun pin(c: Context, kind: String): Boolean {
        val m = AppWidgetManager.getInstance(c)
        return m.isRequestPinAppWidgetSupported && m.requestPinAppWidget(ComponentName(c, kinds[kind] ?: return false), null, null)
    }

    private fun met(facts: JSONObject, kind: String) = facts.optJSONArray("shown")?.let { a -> (0 until a.length()).any { a.getString(it) == kind } } == true

    fun refresh(c: Context) {
        for (k in shown(c)) draw(c, k, ids(c, k))
    }

    /** Android tells the listener first and updates its own list of access a moment later. */
    fun soon(c: Context) {
        Handler(Looper.getMainLooper()).postDelayed({ Capture.later { refresh(c) } }, 1500)
    }

    fun draw(c: Context, kind: String, ids: IntArray) {
        val m = AppWidgetManager.getInstance(c)
        val facts = Outside.facts(c)
        for (id in ids) {
            val o = m.getAppWidgetOptions(id)
            val dp = c.resources.displayMetrics.density
            // Upright phones use the narrow width and the tall height.
            var w = (o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: if (kind == "feed" || kind == "map") 320 else 150) * dp
            var h = (o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: if (kind == "feed") 80 else 160) * dp
            val k = min(1f, 1100f / maxOf(w, h))
            w *= k
            h *= k
            val pic = Pic(c, w.roundToInt(), h.roundToInt(), dp * k)
            val v = when (kind) {
                "chillu" -> chillu(c, pic, facts)
                "feed" -> feed(c, pic, facts)
                "map" -> map(c, pic, facts)
                else -> garage(c, pic, facts)
            }
            v.setImageViewBitmap(R.id.picture, pic.done())
            m.updateAppWidget(id, v)
        }
    }

    // ------------------------------------------------------------------ each one

    private fun chillu(c: Context, p: Pic, facts: JSONObject): RemoteViews {
        val now = LocalDateTime.now()
        val today = now.toLocalDate().toEpochDay()
        val days = facts.optJSONArray("days")
        val d = days?.let { a -> (0 until a.length()).map(a::getJSONObject).firstOrNull { it.getLong("day") == today } }
        val part = when (now.hour) {
            in 5..7 -> "dawn"
            in 8..16 -> "day"
            in 17..20 -> "dusk"
            else -> "night"
        }
        val waiting = Inbox.use(c) { pile ->
            pile.waiting().filter { it.payment.out && !it.taken && it.type == null }.map { Safe.Paid(Instant.ofEpochMilli(it.payment.at).atZone(ZoneId.systemDefault()).toLocalDate().toEpochDay(), it.payment.paise) }
        }
        val known = d?.getBoolean("known") == true
        val safe = if (known) Safe.now(d!!.getLong("today"), d.getInt("left"), today, waiting) else 0
        val mood = when {
            part == "night" -> "sleepy"
            !known -> "idle"
            safe == 0L || d!!.getString("mood") == "rain" -> "sleepy"
            d.getString("mood") == "cloudy" -> "idle"
            else -> "happy"
        }
        p.fill(c.resources.getIdentifier("scene_${part}_$mood", "drawable", c.packageName))
        val hide = facts.optBoolean("hide")
        val big = when {
            !known -> "Hello!"
            safe == 0L -> "Rest day"
            hide -> when (mood) { "happy" -> "Sunny day"; "idle" -> "Easy day"; else -> "Good night" }
            // Whole rupees, rounded down, as in the app.
            else -> Ask.rupees(safe - safe % 100)
        }
        val small = when {
            !known -> "Open me"
            safe == 0L -> "Tea is still allowed"
            hide -> "Tap to see"
            d!!.getBoolean("estimated") -> "About, for today"
            else -> "Safe today"
        }
        p.words(big, small, Paint.Align.CENTER, p.w / 2f, p.h * .11f, p.w * .84f, p.h * .19f)
        val paused = paused(c)
        if (paused) p.pill("Capture paused")
        return simple(c, "$small, $big" + if (paused) ". Capture paused" else "", if (paused) "capture" else "world")
    }

    private fun feed(c: Context, p: Pic, facts: JSONObject): RemoteViews {
        p.sky(0xFFFFF7E6.toInt(), 0xFFDFF3FF.toInt())
        val v = RemoteViews(c.packageName, R.layout.widget_feed)
        val hints = Inbox.hints(c)
        val row = facts.optJSONArray("feed")?.optJSONArray(LocalDateTime.now().hour)
        val who = row?.let { a -> (0 until a.length()).mapNotNull { i -> hints.categories.firstOrNull { it.id == a.getInt(i) } } }.orEmpty()
        val spots = listOf(R.id.eat0, R.id.eat1, R.id.eat2, R.id.eat3)
        for ((i, spot) in spots.withIndex()) {
            val x = who.getOrNull(i)
            val left = p.w / 4f * i
            if (x != null) p.creature(Ask.face(c, x.sprite), RectF(left, 0f, left + p.w / 4f, p.h.toFloat()), x.name)
            v.setContentDescription(spot, if (x == null) "Add expense" else "Feed ${x.creature}, ${x.name}")
            v.setOnClickPendingIntent(spot, tap(c, "add", x?.id))
        }
        if (who.isEmpty()) p.words("Chillara", "Open me", Paint.Align.CENTER, p.w / 2f, p.h * .2f, p.w * .8f, p.h * .4f)
        return v
    }

    private fun map(c: Context, p: Pic, facts: JSONObject): RemoteViews {
        val f = facts.optJSONObject("map")
        val png = if (f == null) null else Outside.picture(c, "map")
        if (png == null) {
            p.sky(0xFFE6F7FB.toInt(), 0xFF9FDBDD.toInt())
            val why = if (met(facts, "map")) "No places yet" else "Tap to wake me"
            p.words("Mini map", why, Paint.Align.LEFT, p.w * .07f, p.h * .30f, p.w * .8f, p.h * .22f)
            return simple(c, "Mini map. $why", "map")
        }
        p.fill(BitmapFactory.decodeByteArray(png, 0, png.size))
        val name = f!!.getString("name")
        val money = if (facts.optBoolean("hide")) "Busiest this month" else Ask.rupees(f.getLong("paise") / 100 * 100)
        p.words(name, money, Paint.Align.LEFT, p.w * .07f, p.h * .26f, p.w * .46f, p.h * .21f)
        return simple(c, "$name, $money", "map")
    }

    private fun garage(c: Context, p: Pic, facts: JSONObject): RemoteViews {
        val f = facts.optJSONObject("garage")
        val png = if (f == null) null else Outside.picture(c, "garage")
        if (png == null) {
            p.sky(0xFFA9D2E3.toInt(), 0xFFCBE4EC.toInt())
            val why = if (met(facts, "garage")) "No EMI yet" else "Tap to wake me"
            p.words("Garage", why, Paint.Align.CENTER, p.w / 2f, p.h * .30f, p.w * .8f, p.h * .2f)
            return simple(c, "Garage. $why", "garage")
        }
        p.fill(BitmapFactory.decodeByteArray(png, 0, png.size))
        val months = f!!.getInt("months")
        val big = "${f.getInt("owned")}% yours"
        val small = if (months == 1) "1 month left" else "$months months left"
        p.words(big, small, Paint.Align.CENTER, p.w / 2f, p.h * .735f, p.w * .86f, p.h * .125f)
        return simple(c, "${f.getString("name")}, $big, $small", "garage")
    }

    // -------------------------------------------------------------------- shared

    private fun simple(c: Context, spoken: String, go: String) = RemoteViews(c.packageName, R.layout.widget_picture).apply {
        setContentDescription(R.id.picture, spoken)
        setOnClickPendingIntent(android.R.id.background, tap(c, go, null))
    }

    private fun tap(c: Context, go: String, cat: Int?): PendingIntent {
        val i = Intent(c, MainActivity::class.java).setAction("widget-$go-$cat").putExtra("go", go).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (cat != null) i.putExtra("cat", "$cat")
        return PendingIntent.getActivity(c, 0, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    /** The same rule as CaptureStatus.paused in Dart. */
    private fun paused(c: Context): Boolean {
        val h = Inbox.hints(c)
        if (!h.on) return false
        val me = ComponentName(c, PaymentListener::class.java)
        val listening = android.provider.Settings.Secure.getString(c.contentResolver, "enabled_notification_listeners").orEmpty()
            .split(':').any { ComponentName.unflattenFromString(it) == me }
        val sms = c.checkSelfPermission(android.Manifest.permission.RECEIVE_SMS) == android.content.pm.PackageManager.PERMISSION_GRANTED
        val last = maxOf(Inbox.prefs(c).getLong("lastSignal", 0), h.since)
        return h.apps.isNotEmpty() && !listening || h.smsOn && !sms || h.apps.isEmpty() && !h.smsOn || last > 0 && System.currentTimeMillis() - last > 7 * 86_400_000L
    }
}

/** A small canvas with the app's fonts. */
class Pic(private val c: Context, val w: Int, val h: Int, private val dp: Float) {
    private val bitmap = Bitmap.createBitmap(maxOf(1, w), maxOf(1, h), Bitmap.Config.ARGB_8888)
    private val canvas = Canvas(bitmap).apply {
        val r = min(26 * dp, h / 2f)
        clipPath(Path().apply { addRoundRect(0f, 0f, w.toFloat(), h.toFloat(), r, r, Path.Direction.CW) })
    }
    private val smooth = Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG)

    fun done() = bitmap

    fun sky(from: Int, to: Int) = canvas.drawPaint(Paint().apply { shader = LinearGradient(0f, 0f, w.toFloat(), h.toFloat(), from, to, Shader.TileMode.CLAMP) })

    fun fill(id: Int) = fill(BitmapFactory.decodeResource(c.resources, id, BitmapFactory.Options().apply { inScaled = false }))

    /** Covers the widget, keeping the picture's shape. */
    fun fill(b: Bitmap?) {
        if (b == null) return sky(0xFFCDE9FF.toInt(), 0xFFFFF8EC.toInt())
        val k = maxOf(w / b.width.toFloat(), h / b.height.toFloat())
        val bw = b.width * k
        val bh = b.height * k
        // Cut from the top so feet and floors stay.
        canvas.drawBitmap(b, null, RectF((w - bw) / 2, h - bh, (w + bw) / 2, h.toFloat()), smooth)
    }

    fun creature(b: Bitmap?, box: RectF, name: String) {
        val text = min(12f * dp, box.height() * .19f)
        val size = min(box.width() * .84f, box.height() - text * 2.1f)
        if (b != null) {
            val top = box.top + text * .35f
            canvas.drawBitmap(b, null, RectF(box.centerX() - size / 2, top, box.centerX() + size / 2, top + size * b.height / b.width), smooth)
        }
        line(name, Paint.Align.CENTER, box.centerX(), box.bottom - text * .75f, box.width() * .92f, text, false)
    }

    fun words(big: String, small: String, align: Paint.Align, x: Float, top: Float, room: Float, size: Float) {
        line(small, align, x, top + size * .42f, room, min(size * .50f, 15 * dp), false, 0xFF4F5B69.toInt())
        line(big, align, x, top + size * 1.40f, room, size, true)
    }

    private fun line(s: String, align: Paint.Align, x: Float, baseline: Float, room: Float, size: Float, round: Boolean, color: Int = 0xFF1F2A37.toInt()) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = font(c, round)
            fontVariationSettings = "'wght' 700"
            textSize = size
            textAlign = align
            this.color = color
        }
        val wide = p.measureText(s)
        if (wide > room) p.textSize = size * room / wide
        canvas.drawText(s, x, baseline, p)
    }

    fun pill(s: String) {
        val t = min(12f * dp, h * .08f)
        val box = RectF(w * .12f, h - t * 2.6f, w * .88f, h - t * .7f)
        canvas.drawRoundRect(box, t, t, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE })
        line(s, Paint.Align.CENTER, box.centerX(), box.centerY() + t * .36f, box.width() * .9f, t, false, 0xFFA8402B.toInt())
    }

    private companion object {
        private val fonts = HashMap<Boolean, Typeface>()

        @Synchronized
        fun font(c: Context, round: Boolean): Typeface = fonts.getOrPut(round) {
            Typeface.createFromAsset(c.assets, "flutter_assets/assets/fonts/${if (round) "BalooChettan2" else "Manrope"}.ttf")
        }
    }
}

abstract class PictureWidget(private val kind: String) : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) = paint(c, ids)
    override fun onAppWidgetOptionsChanged(c: Context, m: AppWidgetManager, id: Int, o: Bundle) = paint(c, intArrayOf(id))

    private fun paint(c: Context, ids: IntArray) {
        val app = c.applicationContext
        val pending = goAsync()
        Capture.later {
            try {
                Widgets.draw(app, kind, ids)
            } finally {
                pending?.finish()
            }
        }
    }
}

class ChilluWidget : PictureWidget("chillu")
class FeedWidget : PictureWidget("feed")
class MapWidget : PictureWidget("map")
class GarageWidget : PictureWidget("garage")
