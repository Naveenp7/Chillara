package com.naveen.chillara

import android.content.ContentValues
import android.content.Context
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.net.Uri
import android.provider.MediaStore
import java.io.File
import java.io.InputStream

/** Saves into the phone's gallery. An app may add its own files without a permission. */
object Gallery {
    fun picture(c: Context, name: String, png: ByteArray) =
        put(c, MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), "$name.png", "image/png", "Pictures/Chillara", png.inputStream())

    fun film(c: Context, name: String, file: File) =
        file.inputStream().use { put(c, MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), "$name.mp4", "video/mp4", "Movies/Chillara", it) }

    private fun put(c: Context, table: Uri, name: String, mime: String, folder: String, from: InputStream) {
        val r = c.contentResolver
        val uri = r.insert(table, ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, folder)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        })!!
        try {
            r.openOutputStream(uri)!!.use { from.copyTo(it) }
            r.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            r.delete(uri, null, null)
            throw e
        }
    }
}

/** Turns RGBA frames into an H.264 film with the phone's own encoder. */
class Film(private val c: Context, private val w: Int, private val h: Int, private val fps: Int) {
    private val file = File.createTempFile("film", ".mp4", c.cacheDir)
    private val codec = MediaCodec.createEncoderByType("video/avc")
    private val muxer = MediaMuxer(file.path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var count = 0L
    private var closed = false
    private val row = ByteArray(w)

    init {
        codec.configure(MediaFormat.createVideoFormat("video/avc", w, h).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
            setInteger(MediaFormat.KEY_BIT_RATE, 6_000_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
            setInteger(MediaFormat.KEY_COLOR_STANDARD, MediaFormat.COLOR_STANDARD_BT709)
            setInteger(MediaFormat.KEY_COLOR_RANGE, MediaFormat.COLOR_RANGE_LIMITED)
            setInteger(MediaFormat.KEY_COLOR_TRANSFER, MediaFormat.COLOR_TRANSFER_SDR_VIDEO)
        }, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        codec.start()
    }

    private fun at(n: Long) = n * 1_000_000L / fps

    fun frame(rgba: ByteArray) {
        require(rgba.size == w * h * 4)
        val i = input()
        paint(codec.getInputImage(i)!!, rgba)
        codec.queueInputBuffer(i, 0, w * h * 3 / 2, at(count++), 0)
        drain(false)
    }

    private fun input(): Int {
        // The encoder frees a buffer once its output is collected.
        repeat(400) {
            val i = codec.dequeueInputBuffer(10_000)
            if (i >= 0) return i
            drain(false)
        }
        error("The encoder is stuck")
    }

    private fun paint(image: android.media.Image, p: ByteArray) {
        val (y, u, v) = image.planes
        for (j in 0 until h) {
            var s = j * w * 4
            for (i in 0 until w) {
                val r = p[s].toInt() and 255
                val g = p[s + 1].toInt() and 255
                val b = p[s + 2].toInt() and 255
                row[i] = (16 + ((47 * r + 157 * g + 16 * b + 128) shr 8)).toByte()
                s += 4
            }
            y.buffer.position(j * y.rowStride)
            y.buffer.put(row, 0, w)
        }
        for (j in 0 until h / 2) {
            for (i in 0 until w / 2) {
                // Average of four pixels, or thin lines would shimmer.
                val s = (j * 2 * w + i * 2) * 4
                val d = s + w * 4
                val r = (p[s].toInt() and 255) + (p[s + 4].toInt() and 255) + (p[d].toInt() and 255) + (p[d + 4].toInt() and 255)
                val g = (p[s + 1].toInt() and 255) + (p[s + 5].toInt() and 255) + (p[d + 1].toInt() and 255) + (p[d + 5].toInt() and 255)
                val b = (p[s + 2].toInt() and 255) + (p[s + 6].toInt() and 255) + (p[d + 2].toInt() and 255) + (p[d + 6].toInt() and 255)
                u.buffer.put(j * u.rowStride + i * u.pixelStride, (128 + ((-26 * r - 87 * g + 112 * b + 512) shr 10)).toByte())
                v.buffer.put(j * v.rowStride + i * v.pixelStride, (128 + ((112 * r - 102 * g - 10 * b + 512) shr 10)).toByte())
            }
        }
    }

    private fun drain(toEnd: Boolean) {
        while (true) {
            val o = codec.dequeueOutputBuffer(info, if (toEnd) 10_000 else 0)
            when {
                o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                }
                o >= 0 -> {
                    if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) info.size = 0
                    if (info.size > 0) muxer.writeSampleData(track, codec.getOutputBuffer(o)!!, info)
                    codec.releaseOutputBuffer(o, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
                }
                !toEnd -> return
            }
        }
    }

    fun save(name: String) {
        try {
            codec.queueInputBuffer(input(), 0, 0, at(count), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
            drain(true)
            muxer.stop()
            Gallery.film(c, name, file)
        } finally {
            close()
        }
    }

    fun close() {
        if (closed) return
        closed = true
        codec.release()
        try {
            muxer.release()
        } catch (_: IllegalStateException) {
            // Nothing had been written yet.
        }
        file.delete()
    }
}
