import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/db/db.dart';
import '../../core/money/money.dart';
import '../../core/whereabouts.dart';
import '../../creatures/critter.dart';
import '../../engine/geo.dart';
import '../../engine/ledger.dart';
import '../timeline/edit.dart';
import 'map_page.dart';

/// Total, top three creatures and favourite shops of one area.
class AreaSheet extends ConsumerWidget {
  const AreaSheet({super.key, required this.title, required this.txs, this.category, this.stamp, this.closer = false});

  final String title;
  final List<Tx> txs;
  final int? category;

  /// First payment here.
  final Tx? stamp;
  final bool closer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    final by = l.byCategory(txs)..removeWhere((k, v) => v <= 0 || (category != null && k != category));
    final top = by.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = category == null ? l.spent(txs) : (by[category] ?? 0);
    final shops = <int, int>{};
    for (final t in txs) {
      if (t.merchantId != null) shops[t.merchantId!] = (shops[t.merchantId!] ?? 0) + 1;
    }
    final often = shops.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(title, style: Type.body(17, color: Tint.inkSoft, weight: 700)), Text(txs.isEmpty ? 'Still in the mist' : Money.format(total), style: Type.display(txs.isEmpty ? 28 : 42))],
              ),
            ),
            if (stamp != null) Stamp(shortDate(stamp!.day.date)),
          ],
        ),
        if (top.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final e in top.take(3))
                if (l.category(e.key) case final c)
                  Column(children: [Face(c == null ? Critter.egg : Critter.of(c), size: 78), Text(Money.format(e.value), style: Type.display(18))]),
            ],
          ),
        ],
        if (often.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final e in often.take(3)) Line(l.merchants[e.key]!.name, value: e.value == 1 ? 'once' : '${e.value} times'),
        ],
        if (closer) ...[const SizedBox(height: 14), ToyButton('Go closer', onTap: () => Navigator.pop(context, true))],
      ],
    );
  }
}

/// A postmark with the date of the first visit.
class Stamp extends StatelessWidget {
  const Stamp(this.text, {super.key, this.size = 74});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'First visit $text',
    excludeSemantics: true,
    child: Transform.rotate(
      angle: -.16,
      child: CustomPaint(
        painter: _StampPainter(),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(Icons.place_rounded, size: size * .3, color: Tint.laterite), Text(text, textScaler: TextScaler.noScaling, style: Type.display(size * .19, color: Tint.laterite))],
            ),
          ),
        ),
      ),
    ),
  );
}

class _StampPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Tint.laterite.withValues(alpha: .75);
    canvas
      ..drawCircle(size.center(Offset.zero), size.width / 2 - 2, p)
      ..drawCircle(size.center(Offset.zero), size.width / 2 - 7, p..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_StampPainter old) => false;
}

/// Payments that could not be put on the map yet.
class LostSheet extends ConsumerWidget {
  const LostSheet({super.key, required this.since});
  final int since;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.ledger;
    final lost = mapTotals(l, l.between(since, ref.watch(todayProvider))).lostTxs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(lost.isEmpty ? 'All on the map' : 'Where was this?', style: Type.display(28)),
        const SizedBox(height: 6),
        for (final t in lost.take(40))
          Line(
            l.merchantName(t).isNotEmpty ? l.merchantName(t) : (t.note.isNotEmpty ? t.note : l.category(t.categoryId)?.name ?? 'Payment'),
            value: '${shortDate(t.day.date)}   ${Money.format(t.amountPaise)}',
            onTap: () => showPaper<void>(context, (_) => PlaceSheet(t.id)),
          ),
      ],
    );
  }
}

/// Puts one payment on the map: here, online, a known place or a district.
class PlaceSheet extends ConsumerStatefulWidget {
  const PlaceSheet(this.txId, {super.key});
  final int txId;

  @override
  ConsumerState<PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends ConsumerState<PlaceSheet> {
  bool _looking = false;

  Future<void> _here(String label) async {
    setState(() => _looking = true);
    final store = ref.store;
    final f = await whereNow(ask: true);
    if (!mounted) return;
    setState(() => _looking = false);
    if (f == null) return say(context, 'Could not find you');
    await store.setPlace(widget.txId, await store.placeAt(f.lat, f.lng, accuracy: f.accuracy, label: label));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.ledger;
    final t = l.txs.where((t) => t.id == widget.txId).firstOrNull;
    if (t == null) return const SizedBox.shrink();
    final name = l.merchantName(t);
    final visits = <int, int>{};
    for (final x in l.txs) {
      if (x.placeId != null) visits[x.placeId!] = (visits[x.placeId!] ?? 0) + 1;
    }
    final known = [for (final p in l.places.values) if (p.label.isNotEmpty) p]..sort((a, b) => (visits[b.id] ?? 0).compareTo(visits[a.id] ?? 0));
    final geo = ref.watch(geoProvider).value;
    Future<void> put(Future<int> Function() place) async {
      await ref.store.setPlace(t.id, await place());
      if (context.mounted) Navigator.pop(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(name.isEmpty ? Money.format(t.amountPaise) : name, style: Type.display(28)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pebble(_looking ? 'Looking…' : 'Right here', on: true, onTap: _looking ? () {} : () => _here(name)),
            if (t.merchantId != null)
              Pebble('It was online', on: false, onTap: () async {
                await ref.store.setOnline(t.merchantId!, true);
                if (context.mounted) Navigator.pop(context);
              }),
            for (final p in known.take(8)) Pebble(p.label, on: false, onTap: () => put(() async => p.id)),
          ],
        ),
        if (geo != null) ...[
          const SizedBox(height: 16),
          Text('Or only the district', style: Type.body(15, color: Tint.inkSoft, weight: 700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in [...geo.districts]..sort((a, b) => a.name.compareTo(b.name))) Pebble(d.name, on: false, onTap: () => put(() => ref.store.roughPlace(d.name, d.cx, d.cy))),
            ],
          ),
        ],
        SoftButton('Edit payment', onTap: () => openEdit(context, t.id)),
      ],
    );
  }
}
