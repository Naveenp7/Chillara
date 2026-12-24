package com.naveen.chillara.capture

import org.json.JSONObject

/** A payment in the inbox, with what the user already decided about it. */
data class Entry(
    val id: String,
    val payment: Payment,
    /** Category id, or null while unknown. */
    val category: Int? = null,
    /** income, refund or transfer when the user said so. */
    val type: String? = null,
    val lat: Double? = null,
    val lng: Double? = null,
    val accuracy: Double? = null,
    /** Already handed to the app. Kept for a while only to recognise duplicates. */
    val taken: Boolean = false,
    /** Changed since it was handed over. */
    val changed: Boolean = false,
    val imported: Boolean = false,
) {
    fun toJson(): JSONObject = JSONObject()
        .put("id", id).put("paise", payment.paise).put("out", payment.out).put("kind", payment.kind.name)
        .put("payee", payment.payee).put("vpa", payment.vpa).put("ref", payment.ref).put("account", payment.account)
        .put("balance", payment.balancePaise).put("bank", payment.bank).put("at", payment.at).put("sms", payment.sms)
        .put("online", payment.online).put("category", category).put("type", type)
        .put("lat", lat).put("lng", lng).put("accuracy", accuracy)
        .put("taken", taken).put("changed", changed).put("imported", imported)

    companion object {
        fun of(o: JSONObject) = Entry(
            o.getString("id"),
            Payment(
                o.getLong("paise"), o.getBoolean("out"), Payment.Kind.valueOf(o.getString("kind")), o.getString("payee"), o.getString("vpa"),
                o.getString("ref"), o.getString("account"), if (o.has("balance")) o.getLong("balance") else null, o.getString("bank"), o.getLong("at"),
                o.getBoolean("sms"), o.getBoolean("online"),
            ),
            if (o.has("category")) o.getInt("category") else null,
            if (o.has("type")) o.getString("type") else null,
            if (o.has("lat")) o.getDouble("lat") else null,
            if (o.has("lng")) o.getDouble("lng") else null,
            if (o.has("accuracy")) o.getDouble("accuracy") else null,
            o.getBoolean("taken"), o.getBoolean("changed"), o.optBoolean("imported"),
        )
    }
}

/** The inbox as a plain list, so its rules can be tested without Android. */
class Pile(entries: List<Entry> = emptyList()) {
    private val list = entries.toMutableList()
    val entries: List<Entry> get() = list

    /** Adds a payment, or merges it into the same one seen before. Returns the entry and whether it is new. */
    fun add(p: Payment, newId: () -> String, imported: Boolean = false): Pair<Entry, Boolean> {
        // A reference beats closeness in time, so look for that first.
        val i = list.indexOfFirst { p.ref.isNotEmpty() && Same.payment(it.payment, p) && it.payment.ref == p.ref }
            .takeIf { it >= 0 } ?: list.indexOfFirst { Same.payment(it.payment, p) }
        if (i < 0) return Entry(newId(), p, imported = imported).also(list::add) to true
        val old = list[i]
        val merged = Same.merge(old.payment, p)
        if (merged != old.payment) list[i] = old.copy(payment = merged, changed = old.taken || old.changed)
        return list[i] to false
    }

    fun update(id: String, change: (Entry) -> Entry): Entry? {
        val i = list.indexOfFirst { it.id == id }
        if (i < 0) return null
        list[i] = change(list[i]).let { if (it.taken) it.copy(changed = true) else it }
        return list[i]
    }

    fun waiting() = list.filter { !it.taken || it.changed }

    fun took(ids: Set<String>) = list.replaceAll { if (it.id in ids) it.copy(taken = true, changed = false) else it }

    /** Handed-over entries stay three days for duplicates, then go. */
    fun forget(now: Long) = list.removeAll { it.taken && !it.changed && now - it.payment.at > KEEP }

    companion object {
        const val KEEP = 3 * 86_400_000L
    }
}
