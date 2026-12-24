package com.naveen.chillara

import android.content.Context
import android.media.MediaRecorder
import android.os.Build
import java.io.File

/** One short voice note, kept in the cache only until it has been read. */
class Recorder(private val context: Context) {
    private var mic: MediaRecorder? = null
    private val file get() = File(context.cacheDir, "voice.aac")

    fun start(): Boolean {
        stop()
        @Suppress("DEPRECATION")
        val m = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(context) else MediaRecorder()
        return try {
            m.setAudioSource(MediaRecorder.AudioSource.VOICE_RECOGNITION)
            m.setOutputFormat(MediaRecorder.OutputFormat.AAC_ADTS)
            m.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            m.setAudioChannels(1)
            m.setAudioSamplingRate(16000)
            m.setAudioEncodingBitRate(32000)
            m.setMaxDuration(30000)
            m.setOutputFile(file)
            m.prepare()
            m.start()
            mic = m
            true
        } catch (e: Exception) {
            m.release()
            false
        }
    }

    fun loudness(): Int = try { mic?.maxAmplitude ?: 0 } catch (e: IllegalStateException) { 0 }

    fun stop(): ByteArray? {
        val m = mic ?: return null
        mic = null
        return try {
            m.stop()
            file.readBytes()
        } catch (e: Exception) {
            null
        } finally {
            m.release()
            file.delete()
        }
    }
}
