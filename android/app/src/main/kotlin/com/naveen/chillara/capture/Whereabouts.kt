package com.naveen.chillara.capture

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.CancellationSignal
import android.os.SystemClock

/** One fix at payment time. Never follows the phone around. */
object Whereabouts {
    private const val FRESH = 10 * 60_000L

    fun allowed(c: Context) = c.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    fun always(c: Context) = c.checkSelfPermission(Manifest.permission.ACCESS_BACKGROUND_LOCATION) == PackageManager.PERMISSION_GRANTED

    fun now(c: Context, found: (Location) -> Unit) {
        if (!allowed(c)) return
        val m = c.getSystemService(LocationManager::class.java)
        try {
            val provider = listOf(LocationManager.FUSED_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER).firstOrNull { m.isProviderEnabled(it) } ?: return
            val stop = CancellationSignal()
            m.getCurrentLocation(provider, stop, c.mainExecutor) { fix ->
                val best = fix ?: recent(m)
                if (best != null) Capture.later { found(best) }
            }
        } catch (_: SecurityException) {
        } catch (_: IllegalArgumentException) {
        }
    }

    /** The last known place, only when it is under ten minutes old. */
    private fun recent(m: LocationManager): Location? = try {
        m.getProviders(true).mapNotNull(m::getLastKnownLocation)
            .filter { SystemClock.elapsedRealtimeNanos() - it.elapsedRealtimeNanos < FRESH * 1_000_000 }
            .minByOrNull { it.accuracy }
    } catch (_: SecurityException) {
        null
    }
}
