package com.naveen.chillara.capture

import java.io.File
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class PileTest {
    private var n = 0
    private val id = { "id${n++}" }
    private fun pay(payee: String = "Raju Tea Stall", paise: Long = 1000, ref: String = "", at: Long = 0, sms: Boolean = false) =
        Payment(paise, true, Payment.Kind.NORMAL, payee, "", ref, "", null, "", at, sms, false)

    @Test fun appThenSmsIsOnePayment() {
        val p = Pile()
        p.add(pay(), id)
        val (e, fresh) = p.add(pay("RAJU TEA", ref = "635912345678", at = 60_000, sms = true), id)
        assertEquals(false, fresh)
        assertEquals("635912345678", e.payment.ref)
        assertEquals(1, p.waiting().size)
    }

    @Test fun lateSmsUpdatesWhatTheAppAlreadyTook() {
        val p = Pile()
        p.add(pay(), id)
        p.took(setOf("id0"))
        assertEquals(0, p.waiting().size)
        p.add(pay(ref = "635912345678", at = 60_000, sms = true), id)
        assertEquals(listOf("id0"), p.waiting().map { it.id })
        p.took(setOf("id0"))
        assertEquals(0, p.waiting().size)
    }

    @Test fun theSameMessageAgainChangesNothing() {
        val p = Pile()
        repeat(3) { p.add(pay(ref = "635912345678"), id) }
        p.took(setOf("id0"))
        p.add(pay(ref = "635912345678"), id)
        assertEquals(0, p.waiting().size)
    }

    @Test fun oldOnesAreForgottenOnlyAfterTheyWereTaken() {
        val p = Pile()
        p.add(pay(), id)
        p.forget(Pile.KEEP * 2)
        assertEquals(1, p.entries.size)
        p.took(setOf("id0"))
        p.forget(Pile.KEEP * 2)
        assertEquals(0, p.entries.size)
    }

    @Test fun survivesBeingWrittenDown() {
        val e = Entry("x", pay(ref = "1").copy(balancePaise = 5), category = 3, type = "income", lat = 10.5, lng = 76.2, accuracy = 20.0)
        assertEquals(e, Entry.of(JSONObject(e.toJson().toString())))
        val bare = Entry("y", pay())
        assertEquals(bare, Entry.of(JSONObject(bare.toJson().toString())))
    }

    @Test fun sureOnlyAfterTwoConfirmations() {
        val h = Hints(JSONObject("""{"shops":[{"name":"Lulu Mart","aliases":"lulu","category":4,"confirmations":2},{"name":"New Place","category":2,"confirmations":1}],
            "categories":[{"id":4,"name":"Groceries","creature":"Thenga","sprite":"thenga"},{"id":2,"name":"Food","creature":"Biri","sprite":"biri"}],"byHour":[[2,4]]}"""))
        assertEquals(4, h.sure("LULU MART"))
        assertEquals(4, h.sure("Lulu"))
        assertNull(h.sure("New Place"))
        assertEquals(listOf("Food", "Groceries"), h.guesses("New Place", 0).map { it.name })
    }

    @Test fun aNewShopIsGuessedByItsWords() {
        val h = Hints(JSONObject("""{"categories":[{"id":3,"name":"Tea","creature":"Chaya","sprite":"chaya"},{"id":1,"name":"Fuel","creature":"T","sprite":"t"}],
            "words":[{"id":3,"words":"tea|chaya"},{"id":1,"words":"petrol|steam"}],"byHour":[[1,3]]}"""))
        assertEquals(listOf("Tea", "Fuel"), h.guesses("RAJU TEA STALL", 0).map { it.name })
        assertNull(h.wordGuess("Steamship Co"))
    }

    @Test fun rupeesUseIndianGroups() {
        assertEquals("₹180", Ask.rupees(18000))
        assertEquals("₹1,00,000.50", Ask.rupees(10000050))
    }

    @Test fun manifestListsEveryPaymentApp() {
        val apps = Parser(File("../../assets/patterns/upi.json").readText()).apps.keys
        val manifest = File("src/main/AndroidManifest.xml").readText()
        assertTrue(apps.filter { "\"$it\"" !in manifest }.toString(), apps.all { "\"$it\"" in manifest })
    }
}
