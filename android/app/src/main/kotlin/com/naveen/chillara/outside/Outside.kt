package com.naveen.chillara.outside

import android.content.Context
import com.naveen.chillara.capture.Vault
import java.io.File
import java.util.Base64
import org.json.JSONObject

/** What the app left for widgets and reminders, encrypted like the inbox. */
object Outside {
    private fun file(c: Context, name: String) = File(File(c.noBackupFilesDir, "outside").apply { mkdirs() }, name)

    @Synchronized
    fun save(c: Context, json: String, pictures: Map<String, ByteArray>) {
        write(c, "facts", json)
        for ((k, v) in pictures) write(c, k, Base64.getEncoder().encodeToString(v))
    }

    private fun write(c: Context, name: String, text: String) {
        val tmp = file(c, "$name.tmp")
        tmp.writeBytes(Vault.seal(text))
        tmp.renameTo(file(c, name))
    }

    private fun read(c: Context, name: String): String? = file(c, name).takeIf { it.exists() }?.readBytes()?.let(Vault::open)

    fun facts(c: Context) = JSONObject(read(c, "facts") ?: "{}")
    fun picture(c: Context, name: String): ByteArray? = read(c, name)?.let { Base64.getDecoder().decode(it) }
}

/** Safe-to-spend on a day the app has not been open, with what was captured since. */
object Safe {
    data class Paid(val day: Long, val paise: Long)

    /**
     * [today] is the figure the app worked out for this day and [left] the days it was spread over.
     * Money paid on earlier days lowers every remaining day a little; money paid today lowers only today.
     */
    fun now(today: Long, left: Int, day: Long, waiting: List<Paid>): Long {
        val before = waiting.filter { it.day < day }.sumOf { it.paise }
        val same = waiting.filter { it.day == day }.sumOf { it.paise }
        return maxOf(0, today - before / maxOf(1, left) - same)
    }
}
