import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../frame_log.dart';
import 'db.dart';

const secrets = FlutterSecureStorage();

final _early = <String, Future<String?>>{};

/// The key store is the slowest part of starting, so ask it at once.
void askEarly() {
  for (final k in ['device', 'dbKey']) {
    _early[k] = secrets.read(key: k)..then((_) => mark('read $k')).ignore();
  }
}

/// The early answer once, a fresh one after that.
Future<String?> readSecret(String key) => _early.remove(key) ?? secrets.read(key: key);

/// The database file is there but its key is not (for example after the phone
/// cleared its key store). Never overwrite the file in that case.
class LostKey implements Exception {}

String randomKey() {
  final r = Random.secure();
  return [for (var i = 0; i < 32; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}

QueryExecutor encrypted(File file, String key, {bool background = true}) {
  void setup(dynamic db) {
    db.execute("PRAGMA key = '$key'");
    db.execute('PRAGMA journal_mode = WAL');
    db.execute('PRAGMA synchronous = NORMAL');
    // Fails here, clearly, if the key is wrong.
    db.select('SELECT count(*) FROM sqlite_master');
  }

  return background ? NativeDatabase.createInBackground(file, setup: setup) : NativeDatabase(file, setup: setup);
}

/// Demo data lives in its own file and never touches the real one.
Future<AppDb> openDb({required bool demo}) async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, demo ? 'demo.db' : 'chillara.db'));
  var key = await readSecret('dbKey');
  if (key == null) {
    if (!demo && file.existsSync()) throw LostKey();
    key = randomKey();
    await secrets.write(key: 'dbKey', value: key);
  }
  return AppDb(encrypted(file, key));
}
