import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/ai/gemini.dart';
import '../core/ai/guard.dart';
import '../core/ai/jobs.dart';
import '../core/db/open.dart';
import '../engine/entry_text.dart';
import 'state.dart';
import 'ui.dart';

/// The Gemini key. It lives only in Keystore-backed storage, never in the
/// database, so no backup can contain it.
class KeyNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => secrets.read(key: 'geminiKey');

  Future<void> put(String? key) async {
    key == null ? await secrets.delete(key: 'geminiKey') : await secrets.write(key: 'geminiKey', value: key);
    state = AsyncData(key);
  }
}

final keyProvider = AsyncNotifierProvider<KeyNotifier, String?>(KeyNotifier.new);

final httpProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

final modelProvider = Provider<String>((ref) => ref.watch(deviceProvider.select((d) => d.value?.values['model'])) ?? geminiModel);

/// Null without a key. Everything must work then too.
final jobsProvider = Provider<Jobs?>((ref) {
  final key = ref.watch(keyProvider).value;
  return key == null || key.isEmpty ? null : Jobs(Gemini(key, model: ref.watch(modelProvider), client: ref.watch(httpProvider)));
});

/// Runs one AI job. Null, with a gentle note, when it did not work out.
Future<T?> tryAi<T>(BuildContext context, Future<T> Function() job) async {
  try {
    return await job();
  } on AiTrouble catch (e) {
    if (context.mounted) say(context, e.text);
    return null;
  }
}

bool _guessing = false;

/// Asks once about new shop names the local rules do not know. The answer only
/// changes which creature is offered first.
Future<void> guessShops(WidgetRef ref) async {
  final jobs = ref.read(jobsProvider), l = ref.read(ledgerProvider).value, store = ref.read(storeProvider).value;
  if (jobs == null || l == null || store == null || _guessing || ref.read(demoProvider) || !l.flag('aiGuess', true)) return;
  final shops = {
    for (final t in l.asking)
      if (l.merchants[t.merchantId] case final m? when m.defaultCategoryId == null && categoryFromWords(m.name) == null && l.settings['guess:${m.id}'] == null && !looksPrivate(m.name)) m.name: m.id,
  }.entries.take(10).toList();
  if (shops.isEmpty) return;
  _guessing = true;
  try {
    final found = await jobs.guess(l, [for (final e in shops) e.key]);
    for (final e in shops) {
      await store.set('guess:${e.value}', found[e.key] ?? 0);
    }
  } on AiTrouble {
    // Tried again another time.
  } finally {
    _guessing = false;
  }
}
