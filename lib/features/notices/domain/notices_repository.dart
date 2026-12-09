import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notice.dart';

/// Thrown by the repository when a load or save fails.
class NoticesException implements Exception {
  const NoticesException([this.message = 'Request failed']);
  final String message;

  @override
  String toString() => 'NoticesException: $message';
}

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});
  Future<void> markRead(String id);
  Future<void> markUnread(String id);

  /// Returns how many notices were updated.
  Future<int> markAllRead();
}

/// Wired up in `main.dart` so the presentation layer never touches `data/`.
final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => throw UnimplementedError('noticesRepositoryProvider not overridden'),
);
