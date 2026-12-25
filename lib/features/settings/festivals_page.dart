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
    final at = birthdayOf(born), birthday = at == null ? null : DateTime(at.year ?? 2000, at.month, at.day);
    Widget art(String sprite) => SizedBox(width: 46, height: 46, child: Center(child: SpriteFrame(sprite, width: 42)));
    return PaperPage(
      title: 'Festivals',
      children: [
        Paper(
          child: Column(
            children: [
              Line('Birthday', leading: art('cake'), value: birthday == null ? 'Not set' : '${shortDate(birthday)}${at!.year == null ? '' : ' ${at.year}'}', onTap: () async {
                final d = await pickDate(context, birthday ?? DateTime(2000), first: DateTime(1920), last: today.date, years: at?.year == null);
                if (d != null) await store.set('birthday', birthdayText(d));
              }),
              if (s != null)
                for (final f in s.festivals)
                  () {
                    final (year, _) = s.next(f, today, l.settings);
                    final day = s.shown(f, today, l.settings);
                    return Line(
                      f.name,
                      leading: art(f.art),
                      value: day == null ? '$year not set' : '${shortDate(day.date)} ${day.year}',
                      onTap: !f.moves
                          ? null
                          : () async {
                              final d = await pickDate(context, day?.date ?? DateTime(year), first: DateTime(year), last: DateTime(year + Seasons.yearsAhead, 12, 31));
                              if (d == null) return;
                              await store.set(f.key(d.year), monthDay(d));
                              // The row keeps showing the nearest year, so say where a later one went.
                              if (context.mounted && day != null && d.year > day.year) say(context, '${f.name} ${d.year} saved');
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
