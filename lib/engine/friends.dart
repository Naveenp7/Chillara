import '../core/db/db.dart';
import 'day.dart';
import 'ledger.dart';

/// What a friend still owes of one share. Money back counts only while its
/// entry exists, so deleting that entry brings the debt back.
int leftOf(Ledger l, Debt d) {
  var left = d.amountPaise;
  for (final p in l.debtPayments) {
    if (p.debtId == d.id && l.txs.any((t) => t.id == p.transactionId)) left -= p.amountPaise;
  }
  return left < 0 ? 0 : left;
}

/// Everything one friend owes, on one boat.
class Boat {
  Boat(this.friend);

  final String friend;

  /// Oldest first.
  final shares = <({Debt debt, Tx tx, int left})>[];

  int get left => shares.fold(0, (s, e) => s + e.left);
  Day get since => shares.first.tx.day;
  List<int> get ids => [for (final s in shares) s.debt.id];
}

String _key(String name) => name.trim().toLowerCase();

/// Friends with something open, longest out first. A deleted payment takes
/// its shares with it.
List<Boat> boatsOf(Ledger l) {
  final by = <String, Boat>{};
  final txs = {for (final d in l.debts) d.transactionId};
  final bills = {for (final t in l.txs) if (t.type == 'expense' && txs.contains(t.id)) t.id: t};
  final open = [for (final d in l.debts) if (d.closedDay == null && bills[d.transactionId] != null) d]
    ..sort((a, b) => bills[a.transactionId]!.occurredAt.compareTo(bills[b.transactionId]!.occurredAt));
  for (final d in open) {
    final left = leftOf(l, d);
    if (left > 0) (by[_key(d.friend)] ??= Boat(d.friend)).shares.add((debt: d, tx: bills[d.transactionId]!, left: left));
  }
  return by.values.toList()..sort((a, b) => a.shares.first.tx.occurredAt.compareTo(b.shares.first.tx.occurredAt));
}

/// Money that arrived by itself and is exactly what this friend owes.
/// Only ever a suggestion: the person decides.
Tx? arrivedFor(Ledger l, Boat b, Day today) {
  final used = {for (final p in l.debtPayments) p.transactionId};
  final left = b.left;
  return l.txs
      .where((t) => t.type == 'income' && t.amountPaise == left && t.day >= b.since && today - t.day <= 14 && !used.contains(t.id) && t.occurredAt > b.shares.first.tx.occurredAt)
      .firstOrNull;
}

/// Names used before, the latest new friend first.
List<String> friendsOf(Ledger l) {
  final seen = <String>{};
  final met = [for (final d in l.debts) if (seen.add(_key(d.friend))) d.friend];
  return met.reversed.toList();
}

/// Equal shares for [people] friends and me. Any odd paisa stays with me, so
/// no friend is ever asked for more than their part.
int equalShare(int paise, int people) => people <= 0 ? 0 : paise ~/ (people + 1);
