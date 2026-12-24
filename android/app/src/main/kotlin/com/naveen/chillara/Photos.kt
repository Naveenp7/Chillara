package com.naveen.chillara

import android.content.Context
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import java.io.ByteArrayOutputStream
import java.io.File

/** Bill photos. Drawing one afresh drops where and with what it was taken. */
object Photos {
    private const val LONGEST = 1600

    fun clean(context: Context, path: String): Map<String, Any> {
        val from = File(path)
        // Applies the camera's rotation by itself.
        val picture = ImageDecoder.decodeBitmap(ImageDecoder.createSource(from)) { d, info, _ ->
            d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val most = maxOf(info.size.width, info.size.height)
            if (most > LONGEST) d.setTargetSize(maxOf(1, info.size.width * LONGEST / most), maxOf(1, info.size.height * LONGEST / most))
        }
        val bytes = ByteArrayOutputStream().also { picture.compress(Bitmap.CompressFormat.JPEG, 82, it) }.toByteArray()
        picture.recycle()
        val to = File.createTempFile("bill", ".jpg", context.cacheDir).apply { writeBytes(bytes) }
        forget(context, path)
        return mapOf("path" to to.path, "jpeg" to bytes)
    }

    /** Only ever removes our own temporary copies. */
    fun forget(context: Context, path: String) {
        val f = File(path).canonicalFile
        if (f.startsWith(context.cacheDir.canonicalFile)) f.delete()
    }
}
