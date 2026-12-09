import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenminschool/features/notices/domain/notice.dart';
import 'package:tenminschool/features/notices/domain/notices_repository.dart';
import 'package:tenminschool/features/notices/presentation/notices_controller.dart';

Notice _notice(String id, {bool read = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 't$id',
  titleBn: 't$id',
  bodyEn: 'b$id',
  bodyBn: 'b$id',
  publishedAt: '10:00:00',
  isRead: read,
);

class FakeRepo implements NoticesRepository {
  FakeRepo(this.items);
  final List<Notice> items;
  bool failSaves = false;
  int saveCalls = 0;
  Completer<void>? hold;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async => items;

  @override
  Future<void> markRead(String id) async {
    saveCalls++;
    await hold?.future;
    if (failSaves) throw const NoticesException();
  }

  @override
  Future<void> markUnread(String id) async {
    saveCalls++;
    if (failSaves) throw const NoticesException();
  }

  @override
  Future<int> markAllRead() async {
    saveCalls++;
    if (failSaves) throw const NoticesException();
    return items.length;
  }
}

void main() {
  late FakeRepo repo;
  late ProviderContainer container;

  Future<void> setUpWith(List<Notice> items) async {
    repo = FakeRepo(items);
    container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
  }

  List<Notice> state() =>
      container.read(noticesControllerProvider).requireValue;
  NoticesController ctrl() =>
      container.read(noticesControllerProvider.notifier);

  test('markRead updates the list and the unread count at once', () async {
    await setUpWith([_notice('a'), _notice('b')]);
    expect(container.read(unreadCountProvider), 2);

    final pending = ctrl().markRead('a');
    expect(container.read(unreadCountProvider), 1); // before the save returns
    expect(await pending, isTrue);
    expect(state().firstWhere((n) => n.id == 'a').isRead, isTrue);
  });

  test('a failed save rolls the notice back to unread', () async {
    await setUpWith([_notice('a')]);
    repo.failSaves = true;

    expect(await ctrl().markRead('a'), isFalse);
    expect(state().single.isRead, isFalse);
    expect(container.read(unreadCountProvider), 1);
  });

  test('double tap while saving only sends one request', () async {
    await setUpWith([_notice('a')]);
    repo.hold = Completer<void>();

    final first = ctrl().markRead('a');
    final second = ctrl().markRead('a');
    repo.hold!.complete();
    await Future.wait([first, second]);

    expect(repo.saveCalls, 1);
  });

  test('mark all read rolls back only what it changed', () async {
    await setUpWith([_notice('a'), _notice('b', read: true), _notice('c')]);
    repo.failSaves = true;

    expect(await ctrl().markAllRead(), isFalse);
    expect(state().map((n) => n.isRead), [false, true, false]);
  });

  test('mark all read succeeds', () async {
    await setUpWith([_notice('a'), _notice('b')]);
    expect(await ctrl().markAllRead(), isTrue);
    expect(container.read(unreadCountProvider), 0);
  });
}
