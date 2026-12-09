import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/debug/failure_gate.dart';

/// A fake server behind Dio. It answers the four endpoints from the brief
/// (plus `/unread`, which the swipe-to-undo bonus needs) from a local JSON file.
/// Read flags are kept in memory, so a GET after a successful POST sees them.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this.gate,
    Map<String, bool> savedReadFlags = const {},
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 600),
    this.assetPath = 'assets/mock/notices.json',
  }) : _saved = savedReadFlags;

  final FailureGate gate;
  final Duration loadDelay;
  final Duration saveDelay;
  final String assetPath;
  final Map<String, bool> _saved;

  List<Map<String, dynamic>>? _notices;

  static final _readOne = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  Future<List<Map<String, dynamic>>> _table() async {
    final cached = _notices;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(assetPath);
    final list = (jsonDecode(raw)['notices'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    // Flags saved on the device win over the ones in the JSON file.
    for (final n in list) {
      final saved = _saved[n['id']];
      if (saved != null) n['is_read'] = saved;
    }
    return _notices = list;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(loadDelay);
      if (gate.consumeLoadFailure()) return _json({'error': 'boom'}, 500);
      final table = await _table();
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final rows = gate.emptyResponse.value
          ? <Map<String, dynamic>>[]
          : table.where((n) => !unreadOnly || n['is_read'] == false).toList();
      return _json({
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': rows,
      });
    }

    if (method == 'POST') {
      await Future<void>.delayed(saveDelay);
      if (gate.consumeSaveFailure()) return _json({'error': 'boom'}, 500);
      final table = await _table();

      if (path == '/notices/read-all') {
        var updated = 0;
        for (final n in table) {
          if (n['is_read'] == false) {
            n['is_read'] = true;
            updated++;
          }
        }
        return _json({'updated': updated});
      }

      final match = _readOne.firstMatch(path);
      if (match != null) {
        final id = match.group(1);
        final read = match.group(2) == 'read';
        final row = table.where((n) => n['id'] == id).firstOrNull;
        if (row == null) return _json({'error': 'not found'}, 404);
        row['is_read'] = read;
        return _json({'id': id, 'is_read': read});
      }
    }

    return _json({'error': 'not found'}, 404);
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
