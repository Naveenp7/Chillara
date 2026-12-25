import 'package:drift/drift.dart';

/// Times are UTC milliseconds plus the offset (minutes) in force at the time.
/// Money is integer paise. Nothing here is ever a double except coordinates.

@DataClassName('Tx')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amountPaise => integer()();

  /// 'out' or 'in'.
  TextColumn get direction => text()();

  /// expense, income, refund, transfer.
  TextColumn get type => text()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get merchantId => integer().nullable()();
  IntColumn get accountId => integer().nullable()();
  IntColumn get occurredAt => integer()();
  IntColumn get tzOffset => integer()();

  /// manual, voice, photo, paste, share, notification, sms, import, demo.
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get upiRef => text().nullable()();
  IntColumn get placeId => integer().nullable()();
  IntColumn get commitmentId => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// done, or ask (a Mystery Egg waiting for an answer).
  TextColumn get status => text().withDefault(const Constant('done'))();

  /// Stops an import from being stored twice.
  TextColumn get uniqueKey => text().nullable().unique()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
}

class SplitItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer()();
  IntColumn get categoryId => integer()();
  IntColumn get amountPaise => integer()();
}

class Merchants extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Lower-case alternative spellings, joined by '|'.
  TextColumn get aliases => text().withDefault(const Constant(''))();
  IntColumn get defaultCategoryId => integer().nullable()();
  IntColumn get defaultPlaceId => integer().nullable()();
  BoolColumn get isOnline => boolean().withDefault(const Constant(false))();
  IntColumn get confirmations => integer().withDefault(const Constant(0))();
  IntColumn get placeConfirmations => integer().withDefault(const Constant(0))();
}

class Places extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get accuracy => real().withDefault(const Constant(0))();
  TextColumn get label => text().withDefault(const Constant(''))();
  TextColumn get districtCode => text().nullable()();
  TextColumn get stateCode => text().nullable()();
  TextColumn get hexId => text()();
}

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();

  /// bank, card, wallet, cash.
  TextColumn get kind => text()();
  TextColumn get lastDigits => text().withDefault(const Constant(''))();
}

@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Sprite name of the creature.
  TextColumn get creatureId => text()();
  TextColumn get creatureName => text()();
  IntColumn get planPaise => integer().withDefault(const Constant(0))();
  IntColumn get colour => integer()();
  IntColumn get sort => integer()();
  BoolColumn get adopted => boolean().withDefault(const Constant(true))();
  BoolColumn get custom => boolean().withDefault(const Constant(false))();
}

class Commitments extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// emi, bill, subscription.
  TextColumn get kind => text()();
  TextColumn get name => text()();
  IntColumn get amountPaise => integer()();

  /// 'monthly:D' or 'yearly:M-D'.
  TextColumn get dueRule => text()();

  /// Days since 1970-01-01.
  IntColumn get startDay => integer()();
  IntColumn get endDay => integer().nullable()();
  IntColumn get principalPaise => integer().nullable()();

  /// Hundredths of a percent: 975 is 9.75% a year.
  IntColumn get rateBp => integer().nullable()();
  IntColumn get outstandingPaise => integer().nullable()();

  /// Day on which [outstandingPaise] was true.
  IntColumn get outstandingDay => integer().nullable()();
  IntColumn get categoryId => integer().nullable()();

  /// scooter, car, item.
  TextColumn get model => text().withDefault(const Constant('item'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

class CommitmentPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get commitmentId => integer()();
  IntColumn get transactionId => integer().nullable()();
  IntColumn get amountPaise => integer()();
  IntColumn get principalPaise => integer().nullable()();
  IntColumn get interestPaise => integer().nullable()();
  IntColumn get dueDay => integer()();
  BoolColumn get extra => boolean().withDefault(const Constant(false))();
}

/// What was chosen for one cycle. Missing rows fall back to settings.
@DataClassName('CycleRow')
class Cycles extends Table {
  IntColumn get startDay => integer()();
  IntColumn get expectedIncomePaise => integer().nullable()();
  IntColumn get carryOverPaise => integer().withDefault(const Constant(0))();
  IntColumn get savingsPaise => integer().nullable()();
  BoolColumn get reviewed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {startDay};
}

class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get targetPaise => integer()();
  IntColumn get createdDay => integer()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
}

/// Experience, one row per earned moment. The key stops double rewards.
/// Never depends on an amount.
class XpEvents extends Table {
  TextColumn get key => text()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get points => integer()();
  IntColumn get day => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

class Rewards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get item => text()();

  /// egg, game, quiz, stamp.
  TextColumn get source => text()();
  IntColumn get day => integer()();
  BoolColumn get placed => boolean().withDefault(const Constant(false))();
}

class QuizHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get questionKey => text()();
  IntColumn get day => integer()();
  BoolColumn get correct => boolean()();
}

class Episodes extends Table {
  /// 'week:DAY' or 'cycle:DAY'.
  TextColumn get key => text()();
  TextColumn get content => text()();
  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {key};
}

/// Days on which the evening tuck-in was done.
class Reviews extends Table {
  IntColumn get day => integer()();

  @override
  Set<Column> get primaryKey => {day};
}

/// A friend's share of something I paid. What is left is always worked out
/// from [DebtPayments], never stored.
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get friend => text()();
  IntColumn get amountPaise => integer()();

  /// The payment the share belongs to.
  IntColumn get transactionId => integer()();
  IntColumn get createdDay => integer()();

  /// Set when it was let go without being paid.
  IntColumn get closedDay => integer().nullable()();
}

/// Money that came back for one share. It counts only while its transaction exists.
class DebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId => integer()();
  IntColumn get transactionId => integer()();
  IntColumn get amountPaise => integer()();
}

class Odometer extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get commitmentId => integer().nullable()();
  IntColumn get day => integer()();
  IntColumn get km => integer()();
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
