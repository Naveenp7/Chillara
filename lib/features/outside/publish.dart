import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/native.dart';
import '../../creatures/atlas.dart';
import '../../engine/day.dart';
import '../../engine/garage.dart';
import '../../engine/ledger.dart';
import '../../engine/reminders.dart';
import '../../engine/safe.dart';
import '../map/map_page.dart';
import 'pictures.dart';

/// Safe-to-spend for the coming days if nothing more is spent, so a widget is
/// right after midnight even when the app stays closed.
List<Map<String, Object>> comingDays(Ledger l, Day today, {int days = 14}) => [
  for (var d = today; d < today + days; d = d.plus(1))
    () {
      final s = safeToSpend(l, d);
      return {'day': d, 'today': s.today, 'left': s.daysLeft, 'known': s.known, 'estimated': s.estimated, 'mood': weatherOf(l, s, d).name};
    }(),
];

String _last = '';

/// Hands widgets and reminders what they need. Never called in demo mode.
Future<void> publishOutside(WidgetRef ref, Ledger l) async {
  final now = DateTime.now(), today = Day.from(now);
  final shown = await Native.widgetsShown();
  final loan = l.commitments.where((c) => c.active && c.kind == 'emi').firstOrNull;
  final view = loan == null ? null : loanView(l, loan, today);

  final facts = <String, Object?>{
    'shown': [...shown],
    'hide': l.flag('widgetHide'),
    'days': comingDays(l, today),
    'feed': feedByHour(l, today),
    if (loan != null && view != null) 'garage': {'name': loan.name, 'owned': (view.owned * 100).floor(), 'months': view.monthsLeft},
    'reminders': [for (final r in planReminders(l, today, now.hour * 60 + now.minute)) r.toJson()],
  };
  final pictures = <String, Uint8List>{};
  if (shown.isNotEmpty) await AtlasStore.instance.init();
  if (shown.contains('map')) {
    final m = await mapPicture(l, await ref.read(geoProvider.future), today);
    if (m != null) {
      facts['map'] = {'name': m.name, 'paise': m.paise};
      pictures['map'] = m.png;
    }
  }
  if (shown.contains('garage') && loan != null) pictures['garage'] = await garagePicture(loan.model, view!.owned);
  final json = jsonEncode(facts), key = '$json${shown.join()}${pictures.values.map((p) => p.length)}';
  if (key == _last) return;
  _last = key;
  await Native.publish(json, pictures);
}
