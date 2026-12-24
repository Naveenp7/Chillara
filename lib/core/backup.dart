import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../engine/ledger.dart';
import 'db/db.dart';

class WrongPassword implements Exception {}

class BadBackup implements Exception {}

const _magic = [0x43, 0x48, 0x4C, 0x52, 1]; // CHLR, version 1
const _rounds = 210000;

/// Every table as JSON, gzipped, then AES-256-GCM with a key made from the
/// password. The Gemini key and app-lock state live elsewhere and are never
/// part of this.
Future<Uint8List> makeBackup(AppDb db, String password) async {
  final tables = <String, Object?>{};
  await db.transaction(() async {
    for (final t in db.allTables) {
      final rows = await db.customSelect('SELECT * FROM "${t.actualTableName}"').get();
      tables[t.actualTableName] = [for (final r in rows) r.data];
    }
  });
  final json = jsonEncode({'schema': db.schemaVersion, 'made': DateTime.now().toUtc().toIso8601String(), 'tables': tables});
  return _sealAway(json, password);
}

// Separate functions, so the isolate receives only these two values.
Future<Uint8List> _sealAway(String json, String password) => Isolate.run(() => _seal(json, password));
Future<Map<String, dynamic>> _unsealAway(Uint8List file, String password) => Isolate.run(() => _unseal(file, password));

Future<Uint8List> _seal(String json, String password) async {
  final cipher = AesGcm.with256bits();
  final salt = SecretKeyData.random(length: 16).bytes;
  final box = await cipher.encrypt(gzip.encode(utf8.encode(json)), secretKey: await _key(password, salt));
  return Uint8List.fromList([..._magic, ...salt, ...box.concatenation()]);
}

Future<SecretKey> _key(String password, List<int> salt) =>
    Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: _rounds, bits: 256).deriveKeyFromPassword(password: password, nonce: salt);

Future<Map<String, dynamic>> _unseal(Uint8List file, String password) async {
  if (file.length < 50) throw BadBackup();
  for (var i = 0; i < _magic.length; i++) {
    if (file[i] != _magic[i]) throw BadBackup();
  }
  final salt = file.sublist(5, 21);
  final box = SecretBox.fromConcatenation(file.sublist(21), nonceLength: 12, macLength: 16);
  final List<int> clear;
  try {
    clear = await AesGcm.with256bits().decrypt(box, secretKey: await _key(password, salt));
  } on SecretBoxAuthenticationError {
    throw WrongPassword();
  }
  return jsonDecode(utf8.decode(gzip.decode(clear))) as Map<String, dynamic>;
}

/// Replaces everything in one transaction, so a failure changes nothing.
Future<void> restoreBackup(AppDb db, Uint8List file, String password) async {
  final data = await _unsealAway(file, password);
  if ((data['schema'] as int) > db.schemaVersion) throw BadBackup();
  final tables = data['tables'] as Map<String, dynamic>;
  await db.transaction(() async {
    for (final t in db.allTables) {
      await db.customStatement('DELETE FROM "${t.actualTableName}"');
      final known = {for (final c in t.$columns) c.$name};
      for (final row in (tables[t.actualTableName] as List? ?? const [])) {
        final r = (row as Map<String, dynamic>)..removeWhere((k, _) => !known.contains(k));
        await db.customInsert(
          'INSERT INTO "${t.actualTableName}" (${r.keys.map((k) => '"$k"').join(',')}) VALUES (${List.filled(r.length, '?').join(',')})',
          variables: [for (final v in r.values) Variable(v)],
        );
      }
    }
  });
  db.markTablesUpdated(db.allTables);
}

/// One line per transaction, readable by any spreadsheet.
String toCsv(Ledger l) {
  String q(Object? v) {
    var s = '${v ?? ''}';
    // Stops a merchant name from running as a spreadsheet formula.
    if (s.startsWith(RegExp(r'[=+\-@]')) && int.tryParse(s) == null && double.tryParse(s) == null) s = "'$s";
    return s.contains(RegExp('[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  final out = StringBuffer('Date,Time,Type,Amount,Category,Merchant,Note,Source,Reference\n');
  for (final t in l.txs) {
    final d = t.day.date, m = t.minute;
    String two(int n) => n.toString().padLeft(2, '0');
    final parts = l.splitsOf(t.id);
    final cat = parts.isEmpty
        ? l.category(t.categoryId)?.name
        : [for (final e in l.shares(t).entries) '${l.category(e.key)?.name ?? 'Unknown'} ${_rupees(e.value.abs())}'].join('; ');
    out.writeln([
      '${d.year}-${two(d.month)}-${two(d.day)}', '${two(m ~/ 60)}:${two(m % 60)}', t.type, _rupees(t.amountPaise),
      cat, l.merchantName(t), t.note, t.source, t.upiRef,
    ].map(q).join(','));
  }
  return out.toString();
}

String _rupees(int p) => '${p ~/ 100}.${(p % 100).toString().padLeft(2, '0')}';
