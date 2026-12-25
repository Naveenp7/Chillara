import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/ui.dart';
import '../../creatures/creature_view.dart';
import '../../engine/seasons.dart';
import '../timeline/pickers.dart';

final seasonsProvider = FutureProvider<Seasons>((_) async => Seasons.parse(await rootBundle.loadString('assets/festivals.json')));

/// The dates behind the seasonal scenes, all of them editable.
class FestivalsPage extends ConsumerWidget {
  const FestivalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger, today = ref.watch(todayProvider), s = ref.watch(seasonsProvider).value;
    final born = l.settings['birthday'], store = ref.store;
    final at = RegExp(r'^(\d\d)-(\d\d)$').firstMatch(born is String ? born : '');
    // 2000 was a leap year, so every birthday exists in it.
    final birthday = at == null ? null : DateTime(2000, int.parse(at[1]!), int.parse(at[2]!));
    Widget art(String sprite) => SizedBox(width: 46, height: 46, child: Center(child: SpriteFrame(sprite, width: 42)));
    return PaperPage(
      title: 'Festivals',
      children: [
        Paper(
          child: Column(
            children: [
              Line('Birthday', leading: art('cake'), value: birthday == null ? 'Not set' : shortDate(birthday), onTap: () async {
                final d = await pickDate(context, birthday ?? DateTime(2000), first: DateTime(2000), last: DateTime(2000, 12, 31));
                if (d != null) await store.set('birthday', monthDay(d));
              }),
              if (s != null)
                for (final f in s.festivals)
                  () {
                    final (year, day) = s.next(f, today, l.settings);
                    return Line(
                      f.name,
                      leading: art(f.art),
                      value: day == null ? '$year not set' : '${shortDate(day.date)} $year',
                      onTap: !f.moves
                          ? null
                          : () async {
                              final d = await pickDate(context, day == null ? DateTime(year) : DateTime(year, day.month, day.dayOfMonth), first: DateTime(year), last: DateTime(year, 12, 31));
                              if (d != null) await store.set(f.key(year), monthDay(d));
                            },
                    );
                  }(),
            ],
          ),
        ),
      ],
    );
  }
}
