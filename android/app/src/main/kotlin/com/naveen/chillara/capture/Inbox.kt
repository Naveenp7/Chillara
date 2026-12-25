package com.naveen.chillara.capture

import android.content.Context
import java.io.File
import java.util.UUID
import org.json.JSONArray
import org.json.JSONObject

/** Everything capture keeps on the phone, encrypted, in the app's private folder. */
object Inbox {
    private fun file(c: Context, name: String) = File(File(c.noBackupFilesDir, "capture").apply { mkdirs() }, name)

    private fun read(c: Context, name: String): String? = file(c, name).takeIf { it.exists() }?.readBytes()?.let(Vault::open)

    private fun write(c: Context, name: String, text: String) {
        // Written beside the old file first, so a crash never leaves half a file.
        val tmp = file(c, "$name.tmp")
        tmp.writeBytes(Vault.seal(text))
        tmp.renameTo(file(c, name))
    }

    private fun load(c: Context): Pile {
        val a = JSONArray(read(c, "inbox") ?: "[]")
        return Pile((0 until a.length()).map { Entry.of(a.getJSONObject(it)) })
    }

    @Synchronized
    fun <T> use(c: Context, job: (Pile) -> T): T {
        val pile = load(c)
        val out = job(pile)
        pile.forget(System.currentTimeMillis())
        write(c, "inbox", JSONArray(pile.entries.map { it.toJson() }).toString())
        return out
    }

    fun newId(): String = UUID.randomUUID().toString()

    // --------------------------------------------------------- what the app told us

    @Volatile private var hints: Hints? = null

    fun hints(c: Context): Hints = hints ?: Hints(JSONObject(read(c, "hints") ?: "{}")).also { hints = it }

    @Synchronized
    fun setHints(c: Context, json: String) {
        write(c, "hints", json)
        hints = Hints(JSONObject(json))
    }

    // ------------------------------------------------------- messages not understood

    @Synchronized
    fun addUnknown(c: Context, sender: String, masked: String) {
        val old = unknown(c).filter { it.getString("text") != masked }
        val all = (listOf(JSONObject().put("sender", sender).put("text", masked)) + old).take(30)
        write(c, "unknown", JSONArray(all).toString())
    }

    fun unknown(c: Context): List<JSONObject> = JSONArray(read(c, "unknown") ?: "[]").let { a -> (0 until a.length()).map(a::getJSONObject) }

    @Synchronized
    fun clearUnknown(c: Context) {
        file(c, "unknown").delete()
    }

    // ---------------------------------------------------------------- heartbeat

    fun prefs(c: Context) = c.getSharedPreferences("capture", Context.MODE_PRIVATE)!!
}

/** A copy of what the app has learned, so capture can work while Flutter is not running. */
class Hints(private val o: JSONObject) {
    data class Category(val id: Int, val name: String, val creature: String, val sprite: String)
    data class Shop(val name: String, val aliases: List<String>, val category: Int?, val confirmations: Int)

    val on = o.optBoolean("on")
    val since = o.optLong("since")
    val smsOn = o.optBoolean("sms")
    val hideAmounts = o.optBoolean("hideAmounts", true)
    val notify = o.optBoolean("notify", true)
    val place = o.optBoolean("place")

    /** Chosen app packages. */
    val apps: Set<String> = o.optJSONArray("apps")?.let { a -> (0 until a.length()).map(a::getString).toSet() }.orEmpty()

    val categories = o.optJSONArray("categories")?.let { a ->
        (0 until a.length()).map(a::getJSONObject).map { Category(it.getInt("id"), it.getString("name"), it.getString("creature"), it.getString("sprite")) }
    }.orEmpty()

    /** Category ids by hour of day, most likely first. */
    private val byHour = o.optJSONArray("byHour")
    fun likely(hour: Int): List<Int> = byHour?.optJSONArray(hour)?.let { a -> (0 until a.length()).map(a::getInt) }.orEmpty()

    private val shops = o.optJSONArray("shops")?.let { a ->
        (0 until a.length()).map(a::getJSONObject).map {
            Shop(it.getString("name"), it.optString("aliases").split('|').filter(String::isNotEmpty), if (it.has("category")) it.getInt("category") else null, it.getInt("confirmations"))
        }
    }.orEmpty()

    fun shop(payee: String): Shop? {
        val f = Parser.fold(payee)
        if (f.isEmpty()) return null
        return shops.firstOrNull { Parser.fold(it.name) == f || f in it.aliases }
    }

    /** Set only after two confirmations; anything less must be asked. */
    fun sure(payee: String): Int? = shop(payee)?.takeIf { it.confirmations >= 2 }?.category

    private val words = o.optJSONArray("words")?.let { a ->
        (0 until a.length()).map(a::getJSONObject).map { it.getInt("id") to Regex("\\b(" + it.getString("words") + ")\\b") }
    }.orEmpty()

    /** "Raju Tea Stall" says tea. Only ever a suggestion on a button. */
    fun wordGuess(payee: String): Int? = words.mapNotNull { (id, r) -> r.find(Parser.fold(payee))?.let { id to it.value.length } }.maxByOrNull { it.second }?.first

    fun guesses(payee: String, hour: Int): List<Category> =
        (listOfNotNull(shop(payee)?.category ?: wordGuess(payee)) + likely(hour)).distinct().mapNotNull { id -> categories.firstOrNull { it.id == id } }.take(2)
}
