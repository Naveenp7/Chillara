import 'package:drift/drift.dart';

import 'db.dart';

CategoriesCompanion _c(int id, String name, String sprite, String creature, int colour) => CategoriesCompanion.insert(
  id: Value(id),
  name: name,
  creatureId: sprite,
  creatureName: creature,
  colour: colour,
  sort: id,
);

/// Fixed ids: the parser, quiz and garage refer to them.
abstract final class Cat {
  static const fuel = 1, food = 2, tea = 3, groceries = 4, vehicle = 5, travel = 6, shopping = 7;
  static const bills = 8, subscriptions = 9, health = 10, fun = 11, family = 12, savings = 13;
}

final seedCategories = [
  _c(Cat.fuel, 'Fuel', 'theepori', 'Theepori', 0xFFFF8B22),
  _c(Cat.food, 'Food', 'biri', 'Biri', 0xFFF7A300),
  _c(Cat.tea, 'Tea & snacks', 'chaya', 'Chaya', 0xFFC98445),
  _c(Cat.groceries, 'Groceries', 'thenga', 'Thenga', 0xFF5DBB46),
  _c(Cat.vehicle, 'Vehicle & EMI', 'chakram', 'Chakram', 0xFF2F6BE0),
  _c(Cat.travel, 'Travel', 'autto', 'Autto', 0xFFF2C200),
  _c(Cat.shopping, 'Shopping', 'kavar', 'Kavar', 0xFFFF6FA5),
  _c(Cat.bills, 'Bills & recharge', 'minnu', 'Minnu', 0xFFEFD000),
  _c(Cat.subscriptions, 'Subscriptions', 'loopy', 'Loopy', 0xFF8B5CF6),
  _c(Cat.health, 'Health', 'thulasi', 'Thulasi', 0xFF4CC79A),
  _c(Cat.fun, 'Fun', 'popo', 'Popo', 0xFFFF6F5E),
  _c(Cat.family, 'Family & giving', 'aana', 'Aana', 0xFFF07F9B),
  _c(Cat.savings, 'Savings', 'nidhi', 'Nidhi', 0xFFE0A21A),
];
