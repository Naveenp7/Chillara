import 'package:drift/drift.dart';

import 'seed.dart';
import 'tables.dart';

part 'db.g.dart';

@DriftDatabase(
  tables: [
    Transactions, SplitItems, Merchants, Places, Accounts, Categories, Commitments, CommitmentPayments,
    Cycles, Goals, XpEvents, Rewards, QuizHistory, Episodes, Reviews, Odometer, Settings, Debts, DebtPayments,
  ],
)
class AppDb extends _$AppDb {
  AppDb(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX tx_time ON transactions (occurred_at)');
      await customStatement('CREATE INDEX tx_ref ON transactions (upi_ref)');
      await batch((b) => b.insertAll(categories, seedCategories));
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(debts);
        await m.createTable(debtPayments);
      }
    },
  );
}
