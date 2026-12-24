import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// The one place the model name lives. Advanced settings can override it.
const geminiModel = 'gemini-3.5-flash-lite';

enum Trouble { key, quota, offline, slow, reply }

class AiTrouble implements Exception {
  const AiTrouble(this.why);
  final Trouble why;

  String get text => switch (why) {
    Trouble.key => 'This key does not work',
    Trouble.quota => 'Free AI limit reached. Offline for now',
    Trouble.offline => 'No internet. Using offline rules',
    Trouble.slow => 'AI is slow. Using offline rules',
    Trouble.reply => 'AI was unsure. Using offline rules',
  };

  @override
  String toString() => 'AiTrouble.${why.name}';
}

sealed class Part {
  const Part();
}

class Words extends Part {
  const Words(this.text);
  final String text;
}

class Media extends Part {
  const Media(this.mime, this.bytes);
  final String mime;
  final Uint8List bytes;
}

/// A tiny client for one endpoint. It never logs, and the key only ever goes
/// in a header.
class Gemini {
  Gemini(this._key, {this.model = geminiModel, http.Client? client, this.patience = const Duration(seconds: 15)}) : _client = client ?? http.Client();

  final String _key;
  final String model;
  final Duration patience;
  final http.Client _client;

  void close() => _client.close();

  /// One schema-shaped reply. [check] turns it into something safe or throws
  /// a FormatException; a bad or slow reply is tried once more.
  Future<T> ask<T>({required String system, required List<Part> parts, required Map<String, Object?> schema, required T Function(Map<String, dynamic>) check, bool retry = true}) async {
    try {
      return await _once(system, parts, schema, check);
    } on AiTrouble catch (e) {
      if (!retry || e.why == Trouble.key || e.why == Trouble.quota) rethrow;
      return _once(system, parts, schema, check);
    }
  }

  Future<T> _once<T>(String system, List<Part> parts, Map<String, Object?> schema, T Function(Map<String, dynamic>) check) async {
    final http.Response r;
    try {
      r = await _client
          .post(
            Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$model:generateContent'),
            headers: {'x-goog-api-key': _key, 'content-type': 'application/json'},
            body: jsonEncode({
              'systemInstruction': {
                'parts': [
                  {'text': system},
                ],
              },
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    for (final p in parts)
                      switch (p) {
                        Words() => {'text': p.text},
                        Media() => {
                          'inlineData': {'mimeType': p.mime, 'data': base64Encode(p.bytes)},
                        },
                      },
                  ],
                },
              ],
              'generationConfig': {
                'thinkingConfig': {'thinkingLevel': 'minimal'},
                'maxOutputTokens': 1500,
                'responseFormat': {
                  'text': {'mimeType': 'APPLICATION_JSON', 'schema': schema},
                },
              },
            }),
          )
          .timeout(patience);
    } on TimeoutException {
      throw const AiTrouble(Trouble.slow);
    } on Exception {
      throw const AiTrouble(Trouble.offline);
    }
    if (r.statusCode == 429) throw const AiTrouble(Trouble.quota);
    if (r.statusCode == 401 || r.statusCode == 403 || (r.statusCode == 400 && r.body.contains('API_KEY_INVALID'))) throw const AiTrouble(Trouble.key);
    if (r.statusCode != 200) throw const AiTrouble(Trouble.reply);
    try {
      final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      final first = (body['candidates'] as List).first as Map<String, dynamic>;
      if (first['finishReason'] != 'STOP') throw const FormatException('unfinished');
      final text = [
        for (final p in (first['content'] as Map)['parts'] as List)
          if ((p as Map)['thought'] != true && p['text'] is String) p['text'],
      ].join();
      return check(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      // Missing fields, wrong types, blocked or cut-off replies all end here.
      throw const AiTrouble(Trouble.reply);
    }
  }
}
