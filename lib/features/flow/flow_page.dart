import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/bake.dart';
import '../../app/feel.dart';
import '../../app/motion.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/money/money.dart';
import '../../creatures/creature_view.dart';
import '../../creatures/critter.dart';
import '../../engine/cycle.dart';
import '../../engine/episode.dart';
import '../../engine/flow.dart';
import '../../engine/insights.dart';
import '../../engine/keepsakes.dart';
import '../../engine/ledger.dart';
import '../garage/garage_page.dart';
import '../map/map_page.dart' show geoProvider;
import '../movie/film.dart' show ReelIcon;
import '../movie/movie_page.dart';
import '../shell/nav_bar.dart' show NavBar;
import '../timeline/edit.dart';
import '../world/stage.dart';
import 'charts.dart';
import 'episode_page.dart';
import 'river.dart';

/// The Salary River and the doors to Garage, charts and the weekly episode.
class FlowScene extends ConsumerStatefulWidget {
  const FlowScene({super.key, required this.size, required this.clock});

  final Size size;
  final StageClock clock;

  /// Set while a side stream is open, so Back goes up the river first.
  static bool deep = false;

  @override
  ConsumerState<FlowScene> createState() => _FlowSceneState();
}

class _FlowSceneState extends ConsumerState<FlowScene> {
  final _path = <String>[];
  final _bake = Bake();
  int _back = 0;
  double _grow = 0;

  @override
  void initState() {
    super.initState();
    widget.clock.addListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) _grow = 1;
  }

  void _tick() => _grow = math.min(1, _grow + widget.clock.dt / .9);

  @override
  void dispose() {
    widget.clock.removeListener(_tick);
    _bake.dispose();
    FlowScene.deep = false;
    super.dispose();
  }

  void _restart(VoidCallback change) => setState(() {
    change();
    _grow = calm(context) ? 1 : 0;
  });

  void _tap(Stream s) {
    Feel.light();
    if (s.kids.isNotEmpty && s.kind != StreamKind.merchant) return _restart(() => _path.add(s.label));
    if (s.parts.isEmpty) return;
    showPaper<void>(context, (_) => PartsSheet(s));
  }

  void _push(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  Cycle _cycle(Ledger l) {
    var c = l.cycle(ref.watch(todayProvider));
    for (var i = 0; i < _back; i++) {
      c = previousCycle(c, l.payday);
    }
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final cycle = _cycle(l);
    final river = salaryRiver(l, cycle);
    var at = river.source;
    for (final (i, step) in [..._path].indexed) {
      final next = at.kids.where((k) => k.label == step).firstOrNull;
      if (next == null) {
        _path.length = i;
        break;
      }
      at = next;
    }
    final root = _path.isEmpty;
    FlowScene.deep = !root;
    final pad = MediaQuery.paddingOf(context);
    final size = widget.size;
    final first = firstDay(l);
    final older = first != null && previousCycle(cycle, l.payday).end >= first;
    final now = DateTime.now();
    final week = episodeWeek(ref.watch(todayProvider), now.hour * 60 + now.minute);
    final episode = episodeOf(l, week);
    final movie = movieOf(l, previousCycle(l.cycle(ref.watch(todayProvider)), l.payday), ref.watch(geoProvider).value);

    final bottom = pad.bottom + 14 + NavBar.height + 34;
    final top = pad.top + 134;
    const doors = 84.0;
    final area = Size(size.width - 16, math.max(120, size.height - top - bottom - doors - 86));
    final plan = RiverPlan(area, at);

    return PopScope(
      canPop: root,
      onPopInvokedWithResult: (did, _) => did ? null : _restart(_path.removeLast),
      child: Stack(
        children: [
          Positioned(
            left: 8,
            top: top,
            width: area.width,
            height: area.height,
            // Each stream also has its own named button below.
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.translucent,
              onTapUp: (d) => switch (plan.hit(d.localPosition)) { final i? => _tap(plan.streams[i].stream), null => null },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: area,
                  painter: RiverPainter(
                    bake: _bake,
                    dpr: MediaQuery.devicePixelRatioOf(context),
                    plan: plan,
                    colour: Color(at.colour),
                    untracked: root && at.paise > 0 ? river.untracked / at.paise : 0,
                    time: () => widget.clock.time,
                    grow: () => growth(_grow),
                    repaint: widget.clock,
                  ),
                ),
              ),
            ),
          ),
          // The water falls out of a cloud.
          if (plan.total > 0)
            Positioned(
              left: size.width / 2 - plan.source * .5 - 44,
              top: top - (plan.source + 88) * .40,
              child: IgnorePointer(child: SpriteFrame('cloud1', width: plan.source + 88)),
            ),
          for (final s in plan.streams)
            Positioned(
              key: ValueKey('${_path.length}${s.stream.label}'),
              left: 8 + s.bottom - s.slot / 2,
              width: s.slot,
              top: top + area.height + 2,
              child: _Mouth(s.stream, l, onTap: s.stream.kids.isEmpty && s.stream.parts.isEmpty ? null : () => _tap(s.stream)),
            ),
          Positioned(left: 12, right: 12, top: pad.top + 8, child: _head(l, cycle, at, river, older)),
          if (plan.total == 0)
            Positioned(left: 40, right: 40, top: top + 90, child: Text(l.salaryPaise == 0 ? 'Set your salary' : 'Waiting for salary', textAlign: TextAlign.center, style: Type.display(26))),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            height: doors,
            child: Row(
              children: [
                _Door('Garage', const SpriteFrame('scooter', frame: 10, width: 74), () => _push(const GaragePage())),
                _Door('Patterns', const CustomPaint(size: Size(56, 44), painter: PebbleIcon()), () => _push(const ChartsPage())),
                if (movie != null)
                  _Door('Movie', const CustomPaint(size: Size(52, 46), painter: ReelIcon()), () => _push(MoviePage(movie)), fresh: l.settings['film:${movie.cycle.start}'] == null),
                if (episode != null)
                  _Door('Episode', const Face(Critter.income, size: 52), () => _push(EpisodePage(episode)), fresh: l.settings['seen:$week'] == null),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(Ledger l, Cycle c, Stream at, SalaryRiver river, bool older) {
    final root = _path.isEmpty;
    return Column(
      children: [
        Row(
          children: [
            if (!root)
              Dot(Icons.arrow_back_rounded, label: 'Back up the river', onTap: () => _restart(_path.removeLast))
            else
              Opacity(opacity: older ? 1 : .3, child: Dot(Icons.chevron_left_rounded, label: 'Earlier', onTap: older ? () => _restart(() => _back++) : null)),
            Expanded(
              child: Column(
                children: [
                  Text(root ? '${shortDate(c.start.date)} – ${shortDate(c.end.date)}' : at.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.body(15, color: Tint.inkSoft, weight: 700)),
                  FittedBox(child: Text(Money.format(root ? river.income : at.paise), maxLines: 1, style: Type.display(44))),
                ],
              ),
            ),
            if (root) Opacity(opacity: _back > 0 ? 1 : .3, child: Dot(Icons.chevron_right_rounded, label: 'Later', onTap: _back > 0 ? () => _restart(() => _back--) : null)) else const SizedBox(width: 48),
          ],
        ),
        if (root && river.untracked > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: Tint.paper, borderRadius: BorderRadius.circular(14), boxShadow: softShadow),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 12, height: 12, decoration: const BoxDecoration(color: Color(riverColoursUntracked), shape: BoxShape.circle)),
                const SizedBox(width: 7),
                Text('Untracked ${Money.format(river.untracked)}', style: Type.body(14, weight: 700)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Picture, name and amount where a stream ends.
class _Mouth extends StatelessWidget {
  const _Mouth(this.s, this.l, {required this.onTap});

  final Stream s;
  final Ledger l;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = l.category(s.categoryId ?? (s.kind == StreamKind.spending ? s.kids.firstOrNull?.categoryId : null));
    final art = switch (s.kind) {
      StreamKind.left => const Icon(Icons.water_drop_rounded, color: Tint.backwater, size: 34),
      StreamKind.more => const Icon(Icons.more_horiz_rounded, color: Tint.inkSoft, size: 34),
      StreamKind.commitments || StreamKind.commitment when s.model != null || s.kind == StreamKind.commitments => SpriteFrame(s.model ?? 'scooter', frame: 10, width: 50),
      _ => Face(c == null ? Critter.egg : Critter.of(c), size: 44),
    };
    return Press(
      label: '${s.label}, ${Money.format(s.paise)}',
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(height: 46, child: OverflowBox(maxWidth: 60, maxHeight: 50, child: art)),
          FittedBox(fit: BoxFit.scaleDown, child: Text(s.label.length > 14 ? '${s.label.substring(0, 12)}…' : s.label, maxLines: 1, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), style: Type.body(12, weight: 700))),
          FittedBox(child: Text(Money.format(s.paise), maxLines: 1, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), style: Type.display(16))),
        ],
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door(this.name, this.art, this.onTap, {this.fresh = false});

  final String name;
  final Widget art;
  final VoidCallback onTap;
  final bool fresh;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Press(
        label: fresh ? '$name, new' : name,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: Tint.paper.withValues(alpha: .92), borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(top: 4, height: 54, width: 78, child: FittedBox(child: art)),
              Positioned(bottom: 6, left: 4, right: 4, child: Text(name, textAlign: TextAlign.center, maxLines: 1, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), style: Type.body(13, weight: 800))),
              if (fresh) const Positioned(top: 8, right: 10, child: CircleAvatar(radius: 6, backgroundColor: Tint.laterite)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Single payments at the end of a stream.
class PartsSheet extends ConsumerWidget {
  const PartsSheet(this.stream, {super.key});
  final Stream stream;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(stream.label, style: Type.body(17, color: Tint.inkSoft, weight: 700)),
        Text(Money.format(stream.paise), style: Type.display(42)),
        const SizedBox(height: 6),
        for (final (t, v) in stream.parts)
          Line(
            stream.kind == StreamKind.merchant || stream.kind == StreamKind.commitment
                ? shortDate(t.day.date)
                : (l.merchantName(t).isEmpty ? shortDate(t.day.date) : l.merchantName(t)),
            value: '${v < 0 ? '+' : ''}${Money.format(v.abs())}',
            onTap: () => openEdit(context, t.id),
          ),
      ],
    );
  }
}
