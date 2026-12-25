import '../core/db/db.dart';
import 'cycle.dart';
import 'day.dart';

/// Everything the app knows, in memory, for one moment. All screens compute
/// from the same Ledger, so an edit shows up everywhere at once.
class Ledger {
  Ledger({
    List<Tx> txs = const [],
    List<SplitItem> splits = const [],
    this.categories = const [],
    List<Merchant> merchants = const [],
    List<Place> places = const [],
    this.accounts = const [],
    this.commitments = const [],
    this.payments = const [],
    List<CycleRow> cycles = const [],
    this.goals = const [],
    this.xp = const [],
    this.rewards = const [],
    this.quiz = const [],
    this.reviews = const {},
    this.odometer = const [],
    this.debts = const [],
    this.debtPayments = const [],
    this.settings = const {},
  }) : merchants = {for (final m in merchants) m.id: m},
       places = {for (final p in places) p.id: p},
       cycleRows = {for (final c in cycles) c.startDay: c},
       txs = txs.where((t) => t.deletedAt == null).toList()..sort(_newestFirst) {
    for (final s in splits) {
      (_splits[s.transactionId] ??= []).add(s);
    }
  }

  static int _newestFirst(Tx a, Tx b) {
    final c = b.occurredAt.compareTo(a.occurredAt);
    return c != 0 ? c : b.id.compareTo(a.id);
  }

  /// Newest first, without deleted ones.
  final List<Tx> txs;
  final List<Category> categories;
  final Map<int, Merchant> merchants;
  final Map<int, Place> places;
  final List<Account> accounts;
  final List<Commitment> commitments;
  final List<CommitmentPayment> payments;
  final Map<int, CycleRow> cycleRows;
  final List<Goal> goals;
  final List<XpEvent> xp;
  final List<Reward> rewards;
  final List<QuizHistoryData> quiz;
  final Set<int> reviews;
  final List<OdometerData> odometer;
  final List<Debt> debts;
  final List<DebtPayment> debtPayments;
  final Map<String, String> settings;
  final Map<int, List<SplitItem>> _splits = {};

  // ----------------------------------------------------------- settings

  int intSetting(String k, int or) => int.tryParse(settings[k] ?? '') ?? or;
  bool flag(String k, [bool or = false]) => settings[k] == null ? or : settings[k] == '1';
  int get payday => flag('calendarMonths') ? 1 : intSetting('payday', 1);
  int get salaryPaise => intSetting('salaryPaise', 0);

  // ------------------------------------------------------------- lookup

  Category? category(int? id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String merchantName(Tx t) => merchants[t.merchantId]?.name ?? '';
  List<SplitItem> splitsOf(int txId) => _splits[txId] ?? const [];

  Cycle cycle(Day day) => cycleOf(day, payday);

  Iterable<Tx> between(int from, int to) => txs.where((t) => t.day >= from && t.day <= to);
  Iterable<Tx> inCycle(Cycle c) => between(c.start, c.end);
  Iterable<Tx> get asking => txs.where((t) => t.status == 'ask');

  /// How one transaction counts per category: spending is positive, a refund
  /// negative. Unknown category is key null. Income and transfers are empty.
  Map<int?, int> shares(Tx t) {
    final sign = t.effect;
    if (sign == 0) return const {};
    final parts = _splits[t.id];
    if (parts == null || parts.isEmpty) return {t.categoryId: sign * t.amountPaise};
    final out = <int?, int>{};
    var rest = t.amountPaise;
    for (final p in parts) {
      out[p.categoryId] = (out[p.categoryId] ?? 0) + sign * p.amountPaise;
      rest -= p.amountPaise;
    }
    // Any unsplit remainder stays with the main category.
    if (rest != 0) out[t.categoryId] = (out[t.categoryId] ?? 0) + sign * rest;
    return out;
  }

  int spent(Iterable<Tx> list) => list.fold(0, (s, t) => s + t.effect * t.amountPaise);

  Map<int?, int> byCategory(Iterable<Tx> list) {
    final out = <int?, int>{};
    for (final t in list) {
      shares(t).forEach((k, v) => out[k] = (out[k] ?? 0) + v);
    }
    return out;
  }
}

extension TxMaths on Tx {
  Day get day => Day.at(occurredAt, tzOffset);
  int get minute => minuteOfDay(occurredAt, tzOffset);

  /// +1 adds to spending, -1 reduces it, 0 does not count.
  int get effect => switch (type) {
    'expense' => 1,
    'refund' => -1,
    _ => 0,
  };
}
