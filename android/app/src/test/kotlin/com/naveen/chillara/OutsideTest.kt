package com.naveen.chillara

import com.naveen.chillara.outside.Planned
import com.naveen.chillara.outside.Quiet
import com.naveen.chillara.outside.Safe
import java.time.LocalDateTime
import org.junit.Assert.assertEquals
import org.junit.Test

class OutsideTest {
    private fun t(day: Int, h: Int, m: Int = 0) = LocalDateTime.of(2026, 12, day, h, m)
    private fun p(at: LocalDateTime, channel: String) = Planned(at, channel, "x", "", "")

    @Test
    fun paymentsWhileClosedLowerTheWidget() {
        assertEquals(50000, Safe.now(50000, 10, 100, emptyList()))
        // Bought today: all of it comes off today.
        assertEquals(30000, Safe.now(50000, 10, 100, listOf(Safe.Paid(100, 20000))))
        // Bought yesterday: spread over the days left.
        assertEquals(48000, Safe.now(50000, 10, 100, listOf(Safe.Paid(99, 20000))))
        assertEquals(0, Safe.now(50000, 10, 100, listOf(Safe.Paid(100, 90000))))
    }

    @Test
    fun saidOnceAndOnTheirDay() {
        val all = listOf(p(t(1, 21), "tuck"), p(t(2, 9), "due"), p(t(2, 21), "tuck"))
        assertEquals(listOf(all[0]), Quiet.ready(all, t(1, 10), t(1, 21, 4)))
        assertEquals(emptyList<Planned>(), Quiet.ready(all, t(1, 21, 4), t(1, 21, 5)))
        assertEquals(t(2, 9), Quiet.next(all, t(1, 21, 4), t(1, 21, 5)))
    }

    @Test
    fun afterARestartOldNewsIsDropped() {
        val all = listOf(p(t(1, 21), "tuck"), p(t(2, 9), "due"))
        // Off from the evening of the 1st to noon on the 2nd.
        assertEquals(listOf(all[1]), Quiet.ready(all, t(1, 10), t(2, 12)))
        assertEquals(emptyList<Planned>(), Quiet.ready(all, t(1, 10), t(4, 12)))
    }

    @Test
    fun lateMessagesStillTellTheTruth() {
        val r = Planned(t(4, 9), "due", "Bike tomorrow", "", "bills", "Bike", t(5, 0).toLocalDate())
        assertEquals("Bike tomorrow", r.title(t(4, 9).toLocalDate()))
        assertEquals("Bike today", r.title(t(5, 8).toLocalDate()))
        assertEquals("Bike in 3 days", r.title(t(2, 9).toLocalDate()))
        assertEquals("Payday", Planned(t(4, 9), "payday", "Payday", "", "").title(t(5, 8).toLocalDate()))
    }

    @Test
    fun nightWaitsForMorning() {
        val all = listOf(p(t(1, 21), "tuck"), p(t(1, 9), "due"))
        assertEquals(emptyList<Planned>(), Quiet.ready(all, t(1, 8), t(1, 23)))
        assertEquals(t(2, 8), Quiet.next(all, t(1, 8), t(1, 23)))
        assertEquals(listOf(all[1]), Quiet.ready(all, t(1, 8), t(2, 8)))
    }
}
