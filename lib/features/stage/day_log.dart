import 'package:flutter/foundation.dart';

import '../../creatures/cast.dart';

/// One fed amount. Phase 0 keeps these in memory only.
@immutable
class Fed {
  const Fed(this.id, this.who, this.paise);

  final int id;
  final Cast who;
  final int paise;
}

class DayLog extends ChangeNotifier {
  final List<Fed> _items = [];
  int _next = 0;

  List<Fed> get items => List.unmodifiable(_items);
  int get totalPaise => _items.fold(0, (s, f) => s + f.paise);

  Fed add(Cast who, int paise) {
    assert(paise > 0);
    final f = Fed(_next++, who, paise);
    _items.add(f);
    notifyListeners();
    return f;
  }

  void undo(int id) {
    _items.removeWhere((f) => f.id == id);
    notifyListeners();
  }
}
