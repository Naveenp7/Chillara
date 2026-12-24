package com.naveen.chillara.capture

import org.json.JSONArray
import org.json.JSONObject

/** One message as it arrived. [sender] is an app package or an SMS sender. */
data class Message(val sms: Boolean, val sender: String, val text: String, val at: Long)

/** A payment read from a message. Everything except amount and direction may be missing. */
data class Payment(
    val paise: Long,
    val out: Boolean,
    val kind: Kind,
    val payee: String,
    val vpa: String,
    val ref: String,
    val account: String,
    val balancePaise: Long?,
    val bank: String,
    val at: Long,
    val sms: Boolean,
    val online: Boolean,
) {
    enum class Kind { NORMAL, REFUND, CARD_BILL }
}

sealed interface Outcome {
    data class Paid(val payment: Payment) : Outcome

    /** Not a payment, or not from a sender that may be trusted. Never stored. */
    data class Dropped(val why: String) : Outcome

    /** From a chosen sender and about money, but not understood. */
    data class Unknown(val masked: String) : Outcome
}

/** Reads payments with patterns from a JSON file. No Android classes, so it can be tested anywhere. */
class Parser(json: String) {
    class Rule(val id: String, val re: Regex, val unless: Regex?)
    class Bank(val id: String, val name: String, val headers: Set<String>, val payee: List<Regex>)

    private val o = JSONObject(json)
    val version = o.getInt("version")
    val apps: Map<String, String> = o.getJSONArray("apps").objects().associate { it.getString("package") to it.getString("name") }
    private val banks = o.getJSONArray("banks").objects().map {
        Bank(it.getString("id"), it.getString("name"), it.getJSONArray("headers").strings().toSet(), it.optJSONArray("payee")?.strings().orEmpty().map(::re))
    }
    private val reject = o.getJSONArray("reject").objects().map { Rule(it.getString("id"), re(it.getString("re")), it.optString("unless").ifEmpty { null }?.let(::re)) }
    private val cardBill = re(o.getString("cardBill"))
    private val refund = re(o.getString("refund"))
    private val balance = re(o.getString("balance"))
    private val debit = re(o.getString("debit"))
    private val credit = re(o.getString("credit"))
    private val amounts = o.getJSONArray("amount").strings().map(::re)
    private val refs = o.getJSONArray("ref").strings().map(::re)
    private val accounts = o.getJSONArray("account").strings().map(::re)
    private val vpa = re(o.getString("vpa"))
    private val payees = o.getJSONArray("payee").strings().map(::re)
    private val online = re(o.getString("online"))

    /** Bank of a sender like VM-SBIUPI or AD-HDFCBK-S; null for phone numbers and strangers. */
    fun bankOf(sender: String): Bank? {
        val m = HEADER.matchEntire(sender.trim().uppercase()) ?: return null
        return banks.firstOrNull { m.groupValues[1] in it.headers }
    }

    fun parse(m: Message): Outcome {
        val bank = if (m.sms) bankOf(m.sender) ?: return Outcome.Dropped("sender") else null
        val app = if (m.sms) null else apps[m.sender] ?: return Outcome.Dropped("sender")
        val text = m.text.replace("\r", "").replace(Regex("[\\u00A0\\t ]+"), " ").trim()
        if (text.isEmpty() || !text.any(Char::isDigit)) return Outcome.Dropped("no amount")

        for (r in reject) if (r.re.containsMatchIn(text) && r.unless?.containsMatchIn(text) != true) return Outcome.Dropped(r.id)

        // Take the balance out first, so it can never be read as the amount.
        val balanceHit = balance.find(text)
        val body = if (balanceHit == null) text else text.removeRange(balanceHit.range)
        val d = debit.find(body)
        val c = credit.find(body)
        val money = amounts.firstNotNullOfOrNull { it.find(body) }
        if (money == null || (d == null && c == null)) {
            return if (money != null && d == null && c == null && balanceHit == null) Outcome.Unknown(mask(text)) else Outcome.Dropped("not a payment")
        }
        val paise = paise(money.groupValues[1]) ?: return Outcome.Unknown(mask(text))
        if (paise <= 0L) return Outcome.Dropped("zero")

        // "debited ...; SHOP credited" is money going out: the first verb is about my account.
        // "X paid you" and "X sent you" contain a debit word but mean money coming in.
        val toMe = c != null && (d == null || c.range.first <= d.range.first)
        val out = !toMe

        val ref = refs.firstNotNullOfOrNull { it.find(body) }?.groupValues?.get(1).orEmpty()
        val account = accounts.firstNotNullOfOrNull { it.find(body) }?.groupValues?.get(1).orEmpty()
        val address = vpa.find(body)?.groupValues?.get(1)?.lowercase().orEmpty()
        val payee = ((bank?.payee.orEmpty()) + payees).firstNotNullOfOrNull { p -> p.find(body)?.groupValues?.get(1)?.let(::cleanName)?.ifEmpty { null } }.orEmpty()

        // A lone verb and number is too little to be sure of anything.
        if (ref.isEmpty() && account.isEmpty() && payee.isEmpty()) return Outcome.Unknown(mask(text))

        val kind = when {
            cardBill.containsMatchIn(body) -> Payment.Kind.CARD_BILL
            !out && refund.containsMatchIn(body) -> Payment.Kind.REFUND
            else -> Payment.Kind.NORMAL
        }
        return Outcome.Paid(
            Payment(
                paise, out, kind, payee, address, ref, account, balanceHit?.let { paise(it.groupValues[1]) },
                bank?.name ?: app.orEmpty(), m.at, m.sms, online.containsMatchIn("$payee $address"),
            ),
        )
    }

    companion object {
        /** Two letters, a dash, six letters or digits, and sometimes a category letter. */
        private val HEADER = Regex("""[A-Z]{2}-?([A-Z0-9]{5,8}?)(?:-[SPTG])?""")

        fun re(s: String) = Regex(s, setOf(RegexOption.IGNORE_CASE, RegexOption.MULTILINE))

        fun paise(s: String): Long? {
            val p = s.replace(",", "").trimEnd('.').split('.')
            val rupees = p[0].toLongOrNull()?.takeIf { p[0].length <= 9 } ?: return null
            return rupees * 100 + if (p.size > 1) p[1].padEnd(2, '0').take(2).toLong() else 0
        }

        /** VPA becomes the part before @; shouting becomes title case. */
        fun cleanName(raw: String): String {
            var s = raw.trim().trim('.', ',', '-', ':', ';', '*', '(', ')', '"').replace(Regex("\\s+"), " ")
            if (s.contains('@')) s = s.substringBefore('@').replace(Regex("[._-]+"), " ").replace(Regex("\\d{4,}"), "").trim()
            s = s.replace(Regex("^(mr|mrs|ms|m/s|shri|smt)\\.? ", RegexOption.IGNORE_CASE), "")
            if (s.length < 2 || s.none(Char::isLetter) || s.length > 60) return ""
            if (Regex("^(your|a/?c|acct|account|bank|upi|vpa|you|my)\\b", RegexOption.IGNORE_CASE).containsMatchIn(s)) return ""
            return if (s == s.uppercase() || s == s.lowercase()) s.lowercase().split(' ').joinToString(" ") { it.replaceFirstChar(Char::uppercase) } else s
        }

        /** Keeps the shape of a message but hides every personal number and address. */
        fun mask(text: String): String = text
            .replace(Regex("[A-Za-z0-9._-]+@[A-Za-z0-9.]+"), "name@bank")
            .replace(Regex("https?://\\S+|www\\.\\S+"), "link")
            .replace(Regex("\\d"), "9")
            .take(300)

        fun fold(s: String) = s.lowercase().replace(Regex("[^a-z0-9]+"), " ").trim()

        /** Similar enough to be the same shop: one starts with the other, or they share a long word. */
        fun similar(a: String, b: String): Boolean {
            val x = fold(a)
            val y = fold(b)
            if (x.isEmpty() || y.isEmpty() || x == y) return true
            val (s, l) = if (x.length <= y.length) x to y else y to x
            if (s.length >= 4 && l.replace(" ", "").startsWith(s.replace(" ", ""))) return true
            val words = x.split(' ').filter { it.length >= 4 }.toSet()
            return y.split(' ').any { it in words }
        }

        private fun JSONArray.objects() = (0 until length()).map { getJSONObject(it) }
        private fun JSONArray.strings() = (0 until length()).map { getString(it) }
    }
}

/** The rules for "this is the same payment, seen twice". */
object Same {
    const val WINDOW = 3 * 60_000L

    fun payment(a: Payment, b: Payment): Boolean {
        if (a.paise != b.paise || a.out != b.out) return false
        if (a.ref.isNotEmpty() && b.ref.isNotEmpty()) return a.ref == b.ref
        return kotlin.math.abs(a.at - b.at) <= WINDOW && Parser.similar(a.payee, b.payee)
    }

    /** Keeps the most detail of both. */
    fun merge(a: Payment, b: Payment) = a.copy(
        payee = listOf(a.payee, b.payee).maxBy { if (it.contains(' ')) it.length + 10 else it.length },
        vpa = a.vpa.ifEmpty { b.vpa },
        ref = a.ref.ifEmpty { b.ref },
        account = a.account.ifEmpty { b.account },
        balancePaise = a.balancePaise ?: b.balancePaise,
        bank = if (a.sms) a.bank else b.bank.ifEmpty { a.bank },
        kind = if (a.kind != Payment.Kind.NORMAL) a.kind else b.kind,
        at = minOf(a.at, b.at),
        online = a.online || b.online,
    )
}
