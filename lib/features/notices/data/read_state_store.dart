import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the read flags the user has changed, so they survive a restart.
/// Stored as one JSON map of `id -> isRead`.
class ReadStateStore {
  ReadStateStore(this._prefs);

  static const _key = 'notice_read_flags';
  final SharedPreferences _prefs;

  Map<String, bool> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as bool),
    );
  }

  Future<void> setFlags(Map<String, bool> changes) {
    final all = load()..addAll(changes);
    return _prefs.setString(_key, jsonEncode(all));
  }
}
