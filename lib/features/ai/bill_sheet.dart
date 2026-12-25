import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/ai.dart';
import '../../app/state.dart';
import '../../app/tokens.dart';
import '../../app/ui.dart';
import '../../core/native.dart';
import '../../engine/bill_text.dart';
import '../../engine/entry_text.dart';

/// A bill photo becomes an amount, shop and date. Null when nothing was chosen.
/// [shared] is a picture another app sent.
Future<Bill?> scanBill(BuildContext context, [String? shared]) => showPaper<Bill>(context, (_) => BillSheet(shared: shared));

class BillSheet extends ConsumerStatefulWidget {
  const BillSheet({super.key, this.shared});

  final String? shared;

  @override
  ConsumerState<BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends ConsumerState<BillSheet> {
  Uint8List? _photo;

  @override
  void initState() {
    super.initState();
    if (widget.shared case final path?) WidgetsBinding.instance.addPostFrameCallback((_) => _use(path));
  }

  Future<void> _pick(ImageSource from) async {
    final XFile? x;
    try {
      x = await ImagePicker().pickImage(source: from);
    } on PlatformException {
      if (mounted) say(context, 'The camera did not open');
      return;
    }
    if (x != null && mounted) await _use(x.path);
  }

  Future<void> _use(String picked) async {
    final ({String path, Uint8List jpeg}) p;
    try {
      p = await Native.cleanPhoto(picked);
    } on PlatformException {
      if (mounted) say(context, 'That picture could not be read');
      return;
    }
    if (mounted) setState(() => _photo = p.jpeg);
    final bill = await _read(p.path, p.jpeg);
    if (mounted) Navigator.pop(context, bill);
  }

  Future<Bill> _read(String path, Uint8List jpeg) async {
    final today = ref.read(todayProvider), l = ref.read(ledgerProvider).requireValue, jobs = ref.read(jobsProvider);
    // The phone always reads it too, so AI figures can be compared.
    var rows = const <String>[];
    final reader = TextRecognizer();
    try {
      final seen = await reader.processImage(InputImage.fromFilePath(path));
      rows = rowsOf([
        for (final b in seen.blocks)
          for (final s in b.lines) (left: s.boundingBox.left, top: s.boundingBox.top, bottom: s.boundingBox.bottom, text: s.text),
      ]);
    } on PlatformException {
      // Then the pad opens empty.
    } finally {
      await reader.close();
      await Native.forgetPhoto(path);
    }
    final local = readBill(rows, today);
    if (jobs != null && mounted) {
      final b = await tryAi(context, () => jobs.bill(l, today, jpeg, amountsIn(rows.join('\n'))));
      if (b != null && b.paise != null) return b;
    }
    final known = l.merchants[l.merchants.values.where((m) => m.name.toLowerCase() == local.shop.toLowerCase()).firstOrNull?.id]?.defaultCategoryId;
    return Bill(paise: local.paise, shop: local.shop, day: local.day, sure: local.sure, categoryId: known ?? categoryFromWords(rows.take(6).join(' ')));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(_photo == null ? 'Bill photo' : 'Reading…', textAlign: TextAlign.center, style: Type.display(28)),
      const SizedBox(height: 10),
      SizedBox(
        height: 200,
        child: Center(
          child: _photo == null
              ? const CustomPaint(size: Size(140, 180), painter: _PaperBill())
              : ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.memory(_photo!, height: 200, cacheHeight: 600, semanticLabel: 'Your bill')),
        ),
      ),
      const SizedBox(height: 14),
      ToyButton('Take photo', busy: _photo != null, onTap: _photo != null ? null : () => _pick(ImageSource.camera)),
      if (_photo == null) SoftButton('Choose a picture', onTap: () => _pick(ImageSource.gallery)),
    ],
  );
}

/// A curled paper bill with a torn end.
class _PaperBill extends CustomPainter {
  const _PaperBill();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas
      ..translate(w / 2, h / 2)
      ..rotate(-.05)
      ..translate(-w / 2, -h / 2);
    final p = Path()..moveTo(0, 12)..quadraticBezierTo(0, 0, 12, 0)..lineTo(w - 12, 0)..quadraticBezierTo(w, 0, w, 12)..lineTo(w, h - 10);
    for (var i = 0; i < 10; i++) {
      p.lineTo(w - w * (i + .5) / 10, h - (i.isEven ? 0 : 10));
    }
    p
      ..lineTo(0, h - 10)
      ..close();
    canvas
      ..drawPath(p.shift(const Offset(6, 10)), Paint()..color = const Color(0x33805A20)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
      ..drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFFFFF), Color(0xFFFFF3DC), Color(0xFFF1DDB8)]).createShader(Offset.zero & size));
    void bar(double x, double y, double len, Color c, [double thick = 8]) => canvas.drawLine(Offset(x, y), Offset(x + len, y), Paint()..color = c..strokeWidth = thick..strokeCap = StrokeCap.round);
    bar(38, 24, w - 76, Tint.gold, 12);
    for (var i = 0; i < 3; i++) {
      bar(18, 54 + i * 22, [52.0, 38.0, 60.0][i], const Color(0xFFD9CDB6));
      bar(w - 42, 54 + i * 22, 24, const Color(0xFFD9CDB6));
    }
    bar(18, 128, 34, Tint.ink, 10);
    bar(w - 58, 128, 40, Tint.backwater, 14);
  }

  @override
  bool shouldRepaint(_PaperBill old) => false;
}
