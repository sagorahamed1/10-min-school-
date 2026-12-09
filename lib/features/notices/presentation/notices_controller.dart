import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';

part 'notices_controller.g.dart';

enum NoticeFilter { all, unread }

@riverpod
class StatusFilter extends _$StatusFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;
  void set(NoticeFilter value) => state = value;
}

/// `null` means every category.
@riverpod
class CategoryFilter extends _$CategoryFilter {
  @override
  NoticeCategory? build() => null;
  void set(NoticeCategory? value) => state = value;
}

/// The notice that is currently open. Kept here so the Unread filter can keep
/// showing a card that was just read instead of making it vanish under the finger.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;
  void toggle(String id) => state = state == id ? null : id;
  void clear() => state = null;
}

@riverpod
class NoticesController extends _$NoticesController {
  // Ids with a save in flight. A second tap on the same notice is ignored.
  final Set<String> _saving = {};
  bool _savingAll = false;

  NoticesRepository get _repo => ref.read(noticesRepositoryProvider);

  @override
  Future<List<Notice>> build() => _repo.fetchNotices();

  /// Pull to refresh. Keeps the current list on screen and returns false on failure.
  Future<bool> refresh() async {
    try {
      final fresh = await _repo.fetchNotices();
      state = AsyncData(fresh);
      return true;
    } on NoticesException {
      return false;
    }
  }

  /// Marks one notice read straight away and saves in the background.
  /// Returns false if the save failed and the change was rolled back.
  Future<bool> markRead(String id) async {
    final current = _find(id);
    if (current == null || current.isRead) return true;
    if (!_saving.add(id)) return true;

    _setRead([id], true);
    try {
      await _repo.markRead(id);
      return true;
    } on NoticesException {
      _setRead([id], false);
      return false;
    } finally {
      _saving.remove(id);
    }
  }

  /// Used by swipe and by its Undo. Same optimistic flow, either direction.
  Future<bool> setRead(String id, bool read) async {
    final current = _find(id);
    if (current == null || current.isRead == read) return true;
    if (!_saving.add(id)) return false;

    _setRead([id], read);
    try {
      await (read ? _repo.markRead(id) : _repo.markUnread(id));
      return true;
    } on NoticesException {
      _setRead([id], !read);
      return false;
    } finally {
      _saving.remove(id);
    }
  }

  Future<bool> markAllRead() async {
    final list = state.value;
    if (list == null || _savingAll) return true;
    final unreadIds = [
      for (final n in list)
        if (!n.isRead) n.id,
    ];
    if (unreadIds.isEmpty) return true;

    _savingAll = true;
    _setRead(unreadIds, true);
    try {
      await _repo.markAllRead();
      return true;
    } on NoticesException {
      // Only undo the ones this call changed.
      _setRead(unreadIds, false);
      return false;
    } finally {
      _savingAll = false;
    }
  }

  Notice? _find(String id) => state.value?.where((n) => n.id == id).firstOrNull;

  void _setRead(List<String> ids, bool read) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final n in list) ids.contains(n.id) ? n.copyWith(isRead: read) : n,
    ]);
  }
}

@riverpod
int unreadCount(Ref ref) {
  final list = ref.watch(noticesControllerProvider).value ?? const [];
  return list.where((n) => !n.isRead).length;
}
