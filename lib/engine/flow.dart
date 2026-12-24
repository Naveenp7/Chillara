import '../core/db/db.dart';
import '../core/db/seed.dart';
import 'cycle.dart';
import 'ledger.dart';
import 'safe.dart';

enum StreamKind { source, commitments, spending, savings, left, category, commitment, merchant, more }

/// A stretch of the Salary River. The streams it splits into always add up to
/// it exactly; the last ones hold the single payments.
class Stream {
  Stream(this.kind, this.label, this.paise, this.colour, {this.categoryId, this.model, this.parts = const [], this.split});

  final StreamKind kind;
  final String label;
  final int paise;
  final int colour;
  final int? categoryId;

  /// Picture for a commitment.
  final String? model;

  /// Payments inside, each with the share that belongs here.
  final List<(Tx, int)> parts;
  final List<Stream> Function()? split;
  late final List<Stream> kids = split?.call() ?? const [];
}

const riverColours = (commitments: 0xFF2F6BE0, spending: 0xFFF07A2E, savings: 0xFF8A5CD6, left: 0xFF14A8A0, untracked: 0xFF8B97A6);

class SalaryRiver {
  const SalaryRiver(this.cycle, this.income, this.carried, this.untracked, this.source);

  final Cycle cycle;

  /// Everything that came in, [carried] from the last cycle included.
  final int income;
  final int carried;

  /// Spent with no known income behind it. Shown, never hidden.
  final int untracked;

  /// Splits into commitments, spending, savings and left; adds up to
  /// [income] + [untracked].
  final Stream source;
}

int _sum(Iterable<(Tx, int)> p) => p.fold(0, (a, x) => a + x.$2);

/// Biggest first; more than [keep] are gathered into one "More".
List<Stream> _tidy(List<Stream> all, {int keep = 6}) {
  final s = [for (final x in all) if (x.paise != 0 || x.parts.isNotEmpty) x]..sort((a, b) => b.paise.compareTo(a.paise));
  if (s.length <= keep) return s;
  final rest = s.sublist(keep - 1);
  return [
    ...s.take(keep - 1),
    Stream(StreamKind.more, 'More', rest.fold(0, (a, x) => a + x.paise), 0xFF8B97A6, parts: [for (final x in rest) ...x.parts], split: () => _tidy(rest)),
  ];
}

List<Stream> _shops(Ledger l, List<(Tx, int)> parts, int colour, int? category) {
  final by = <String, List<(Tx, int)>>{};
  for (final p in parts) {
    (by[l.merchantName(p.$1)] ??= []).add(p);
  }
  return _tidy([
    for (final e in by.entries) Stream(StreamKind.merchant, e.key.isEmpty ? 'Unnamed' : e.key, _sum(e.value), colour, categoryId: category, parts: e.value),
  ]);
}

SalaryRiver salaryRiver(Ledger l, Cycle c) {
  final carried = l.cycleRows[c.start]?.carryOverPaise ?? 0;
  final income = incomeIn(l, c) + carried;
  final due = <(Tx, int)>[], saved = <(Tx, int)>[], spent = <int?, List<(Tx, int)>>{};
  for (final t in l.inCycle(c)) {
    if (t.effect == 0) continue;
    if (t.commitmentId != null) {
      due.add((t, t.effect * t.amountPaise));
      continue;
    }
    l.shares(t).forEach((k, v) => k == Cat.savings ? saved.add((t, v)) : (spent[k] ??= []).add((t, v)));
  }
  final spending = [for (final p in spent.values) ...p];
  final out = _sum(due) + _sum(saved) + _sum(spending);
  final left = income - out;

  List<Stream> commitments() {
    final by = <int, List<(Tx, int)>>{};
    for (final p in due) {
      (by[p.$1.commitmentId!] ??= []).add(p);
    }
    return _tidy([
      for (final e in by.entries)
        () {
          final x = l.commitments.where((c) => c.id == e.key).firstOrNull;
          return Stream(StreamKind.commitment, x?.name ?? 'Old commitment', _sum(e.value), riverColours.commitments, categoryId: x?.categoryId, model: x?.kind == 'emi' ? x!.model : null, parts: e.value);
        }(),
    ]);
  }

  List<Stream> categories() => _tidy([
    for (final e in spent.entries)
      () {
        final x = l.category(e.key);
        final colour = x?.colour ?? 0xFFB9A7E6;
        return Stream(StreamKind.category, x?.name ?? 'Mystery', _sum(e.value), colour, categoryId: e.key, parts: e.value, split: () => _shops(l, e.value, colour, e.key));
      }(),
  ]);

  final streams = [
    Stream(StreamKind.commitments, 'EMIs & bills', _sum(due), riverColours.commitments, parts: due, split: commitments),
    Stream(StreamKind.spending, 'Spending', _sum(spending), riverColours.spending, parts: spending, split: categories),
    Stream(StreamKind.savings, 'Savings', _sum(saved), riverColours.savings, categoryId: Cat.savings, parts: saved, split: () => _shops(l, saved, riverColours.savings, Cat.savings)),
    Stream(StreamKind.left, 'Left', left < 0 ? 0 : left, riverColours.left),
  ];
  final untracked = left < 0 ? -left : 0;
  return SalaryRiver(c, income, carried, untracked, Stream(StreamKind.source, 'Salary River', income + untracked, riverColours.left, split: () => streams));
}
