package com.naveen.chillara

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool

/** Four tiny sounds, loaded the first time one is wanted. */
class Sounds(private val c: Context) {
    private val pool = SoundPool.Builder().setMaxStreams(4).setAudioAttributes(
        AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build(),
    ).build()
    private val ready = mutableSetOf<Int>()
    private var first = 0
    private val ids = mapOf("wood" to R.raw.wood, "bubble" to R.raw.bubble, "coin" to R.raw.coin, "pop" to R.raw.pop)

    init {
        pool.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) ready += id
            // The sound that woke us up is still wanted.
            if (id == first) start(id)
        }
    }

    private val loaded = ids.mapValues { pool.load(c, it.value, 1) }

    fun play(name: String) {
        val id = loaded[name] ?: return
        if (id in ready) start(id) else first = id
    }

    private fun start(id: Int) {
        // A silent phone stays silent.
        val mode = c.getSystemService(AudioManager::class.java).ringerMode
        if (mode == AudioManager.RINGER_MODE_NORMAL) pool.play(id, 1f, 1f, 1, 0, 1f)
    }

    fun close() = pool.release()
}
