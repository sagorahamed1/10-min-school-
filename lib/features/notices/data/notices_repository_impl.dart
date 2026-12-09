import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import 'notice_dto.dart';
import 'read_state_store.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final ReadStateStore _store;

  /// Ids we know about, so "mark all" can persist every flag.
  final Set<String> _knownIds = {};

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final rows = (res.data!['notices'] as List)
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>).toDomain())
          .toList();
      _knownIds.addAll(rows.map((n) => n.id));
      return rows;
    });
  }

  @override
  Future<void> markRead(String id) => _setOne(id, read: true);

  @override
  Future<void> markUnread(String id) => _setOne(id, read: false);

  Future<void> _setOne(String id, {required bool read}) {
    return _guard(() async {
      await _dio.post<void>('/notices/$id/${read ? 'read' : 'unread'}');
      await _store.setFlags({id: read});
    });
  }

  @override
  Future<int> markAllRead() {
    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
      await _store.setFlags({for (final id in _knownIds) id: true});
      return res.data!['updated'] as int;
    });
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw NoticesException(e.message ?? 'Network error');
    }
  }
}
