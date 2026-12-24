package com.naveen.chillara.capture

import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * All messages here are MADE UP, written in the style of each sender.
 * Replace them with masked real ones from the "Improve parser" screen.
 */
class ParserTest {
    private val parser = Parser(File("../../assets/patterns/upi.json").readText())
    private val r = "635912345678"

    private fun sms(sender: String, text: String, at: Long = 0) = parser.parse(Message(true, sender, text, at))
    private fun app(pkg: String, text: String, at: Long = 0) = parser.parse(Message(false, pkg, text, at))
    private fun paid(o: Outcome): Payment = (o as? Outcome.Paid)?.payment ?: throw AssertionError("not read: $o")

    private fun check(o: Outcome, paise: Long, out: Boolean, payee: String, ref: String = r, account: String = "1234", kind: Payment.Kind = Payment.Kind.NORMAL) {
        val p = paid(o)
        assertEquals("amount", paise, p.paise)
        assertEquals("direction", out, p.out)
        assertEquals("payee", payee, p.payee)
        assertEquals("ref", ref, p.ref)
        assertEquals("account", account, p.account)
        assertEquals("kind", kind, p.kind)
    }

    @Test fun debits() {
        check(sms("VM-SBIUPI", "Dear UPI user A/C X1234 debited by 180.0 on date 24Dec26 trf to SREE KRISHNA BAKER Refno $r. If not u? call 1800111109. -SBI"), 18000, true, "Sree Krishna Baker")
        check(sms("AD-HDFCBK-S", "Sent Rs.180.00\nFrom HDFC Bank A/C *1234\nTo SREE KRISHNA BAKERY\nOn 24/12/26\nRef $r\nNot You?\nCall 18002586161/SMS BLOCK UPI to 7308080808"), 18000, true, "Sree Krishna Bakery")
        check(sms("JD-ICICIT-S", "ICICI Bank Acct XX123 debited for Rs 1,180.50 on 24-Dec-26; SREE KRISHNA credited. UPI:$r. Call 18002662 for dispute."), 118050, true, "Sree Krishna", account = "123")
        check(sms("AX-AXISBK-S", "INR 180.00 debited\nA/c no. XX1234\n24-12-26, 13:05:11\nUPI/P2M/$r/SREE KRISHNA BAKERY\nNot you? SMS BLOCKUPI"), 18000, true, "Sree Krishna Bakery")
        check(sms("VK-KOTAKB-S", "Sent Rs.180.00 from Kotak Bank AC X1234 to sree.krishna@okhdfc on 24-12-26.UPI Ref $r. Not you, kotak.com/KBANKT/Fraud"), 18000, true, "Sree Krishna")
        check(sms("VM-FEDBNK", "Rs 180.00 debited via UPI on 24-12-2026 13:05:11 to VPA sreekrishna@okhdfcbank.Ref No $r.Small txns?Use UPI Lite!-Federal Bank"), 18000, true, "Sreekrishna", account = "")
        check(sms("JM-SIBSMS", "UPI Debit:Rs.180.00, A/c X1234, on 24-12-26 13:05:11, RRN:$r, to: SREE KRISHNA BAKERY. Final balance is Rs.12345.67.-SIB"), 18000, true, "Sree Krishna Bakery")
        check(sms("AD-CANBNK", "Rs.180.00 paid thru A/C XX1234 on 24-12-26 13:05:11 to SREE KRISHNA, UPI Ref $r. If not done, SMS BLOCKUPI to 9901771222.-Canara Bank"), 18000, true, "Sree Krishna")
    }

    @Test fun balanceIsNeverTheAmount() {
        val p = paid(sms("JM-SIBSMS", "Final balance is Rs.12345.67. UPI Debit:Rs.180.00, A/c X1234, RRN:$r, to: SREE KRISHNA BAKERY."))
        assertEquals(18000L, p.paise)
        assertEquals(1234567L, p.balancePaise)
    }

    @Test fun credits() {
        check(sms("VM-SBIUPI", "Dear SBI User, your A/c X1234-credited by Rs.500 on 24Dec26 transfer from ANIL K Ref No $r -SBI"), 50000, false, "Anil K")
        check(sms("AD-HDFCBK-S", "Credit Alert!\nRs.500.00 credited to HDFC Bank A/c XX1234 on 24-12-26 from VPA anil.k@okaxis (UPI $r)"), 50000, false, "Anil K")
        check(app(GPAY, "Anil K paid you ₹500.00"), 50000, false, "Anil K", ref = "", account = "")
    }

    @Test fun apps() {
        check(app(GPAY, "You paid ₹180 to Sree Krishna Bakery"), 18000, true, "Sree Krishna Bakery", ref = "", account = "")
        check(app("com.phonepe.app", "Payment successful\nPaid ₹1,250 to SREE KRISHNA BAKERY"), 125000, true, "Sree Krishna Bakery", ref = "", account = "")
        check(app("net.one97.paytm", "Paid Rs. 45.50 to Raju Tea Stall from State Bank Of India"), 4550, true, "Raju Tea Stall", ref = "", account = "")
    }

    @Test fun refunds() {
        check(sms("AD-HDFCBK-S", "Refund of Rs.299.00 credited to HDFC Bank A/c XX1234 on 24-12-26 from VPA amazon@apl (UPI $r)"), 29900, false, "Amazon", kind = Payment.Kind.REFUND)
        assertTrue(paid(sms("AD-HDFCBK-S", "Refund of Rs.299.00 credited to HDFC Bank A/c XX1234 on 24-12-26 from VPA amazon@apl (UPI $r)")).online)
    }

    @Test fun cardBill() {
        assertEquals(Payment.Kind.CARD_BILL, paid(sms("AD-HDFCBK-S", "Payment of Rs.8,000.00 received towards your HDFC Bank Credit Card ending 9876 on 24-12-26")).kind)
    }

    @Test fun droppedAndNeverStored() {
        val cases = mapOf(
            "otp" to "482913 is your OTP for txn of Rs.180.00 at SREE KRISHNA on HDFC Bank card 1234. Do not share OTP",
            "failed" to "Your UPI payment of Rs.180.00 to SREE KRISHNA from A/c XX1234 has failed. Ref $r",
            "pending" to "Your payment of Rs.180 to SREE KRISHNA is pending. Ref $r",
            "collect" to "ANIL K has requested Rs.180 from you on UPI. Approve in app before 25-12-26",
            "future" to "Rs.119.00 will be debited from your HDFC Bank A/c XX1234 on 26-12-26 for Music Autopay",
            "offer" to "Get up to Rs.500 cashback on your next recharge! T&C apply",
        )
        for ((why, text) in cases) assertEquals(text, Outcome.Dropped(why), sms("AD-HDFCBK-S", text))
        assertEquals(Outcome.Dropped("not a payment"), sms("AD-HDFCBK-S", "Available balance in A/c XX1234 is Rs.12,345.67 as on 24-12-26"))
        assertEquals(Outcome.Dropped("future"), app(GPAY, "Your electricity bill of ₹840 is due on 28 Dec"))
        assertEquals(Outcome.Dropped("collect"), app("com.phonepe.app", "Anil K has requested ₹200"))
    }

    @Test fun autopayThatReallyHappenedCounts() {
        val p = paid(sms("AD-HDFCBK-S", "Rs.119.00 has been debited from HDFC Bank A/c XX1234 to MUSIC INDIA on 26-12-26 towards Autopay set up on 1-1-26. Ref $r"))
        assertEquals(11900L, p.paise)
        assertTrue(p.out)
    }

    @Test fun warningAboutOtpInARealPaymentIsFine() {
        assertEquals(18000L, paid(sms("AD-HDFCBK-S", "Rs.180.00 debited from A/c XX1234 to SREE KRISHNA on 24-12-26. UPI Ref $r. Never share OTP with anyone.")).paise)
    }

    @Test fun strangersAreIgnored() {
        val text = "Rs.180.00 debited from A/c XX1234 to SREE KRISHNA. Ref $r"
        for (s in listOf("+919876543210", "9876543210", "56161", "VM-WINBIG", "HDFCBANK-OFFICIAL", "AD-HDFCBKX", "")) assertEquals(s, Outcome.Dropped("sender"), sms(s, text))
        assertEquals(Outcome.Dropped("sender"), app("com.whatsapp", "You paid ₹180 to Sree Krishna Bakery"))
    }

    @Test fun unknownIsMasked() {
        val o = sms("AD-HDFCBK-S", "Rs.180.00 moved, code 1234567890 for anil@okaxis see https://x.y/z")
        val masked = (o as Outcome.Unknown).masked
        assertEquals("Rs.999.99 moved, code 9999999999 for name@bank see link", masked)
    }

    @Test fun samePaymentTwice() {
        val a = paid(app(GPAY, "You paid ₹180 to Sree Krishna Bakery", 1_000))
        val b = paid(sms("VM-SBIUPI", "Dear UPI user A/C X1234 debited by 180.0 on date 24Dec26 trf to SREE KRISHNA BAKER Refno $r. -SBI", 61_000))
        assertTrue(Same.payment(a, b))
        val m = Same.merge(a, b)
        assertEquals(listOf("Sree Krishna Bakery", r, "1234", 1_000L), listOf(m.payee, m.ref, m.account, m.at))
    }

    @Test fun differentPaymentsStayApart() {
        val a = paid(app(GPAY, "You paid ₹10 to Raju Tea Stall", 0))
        assertFalse("later", Same.payment(a, a.copy(at = 181_000)))
        assertFalse("other shop", Same.payment(a, a.copy(payee = "Kaapi Corner")))
        assertFalse("other amount", Same.payment(a, a.copy(paise = 1100)))
        assertFalse("money back", Same.payment(a, a.copy(out = false)))
        assertFalse("two references", Same.payment(a.copy(ref = "111111111111"), a.copy(ref = "222222222222")))
        assertTrue("one reference, any time", Same.payment(a.copy(ref = r), a.copy(ref = r, at = 9_000_000)))
    }

    private companion object {
        const val GPAY = "com.google.android.apps.nbu.paisa.user"
    }
}
