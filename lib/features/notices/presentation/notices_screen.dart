import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';
import 'notices_controller.dart';
import 'widgets/debug_sheet.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_skeleton.dart';
import 'widgets/state_views.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  void _snack(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Notice n) async {
    ref.read(expandedNoticeProvider.notifier).toggle(n.id);
    if (!n.isRead) await _markRead(context, ref, n.id);
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, String id) async {
    final ok = await ref.read(noticesControllerProvider.notifier).markRead(id);
    if (!ok && context.mounted) {
      _snack(
        context,
        'saveFailedRead'.tr(),
        actionLabel: 'retry'.tr(),
        onAction: () => _markRead(context, ref, id),
      );
    }
  }

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(noticesControllerProvider.notifier).markAllRead();
    if (!context.mounted) return;
    if (ok) {
      _snack(context, 'markedAllRead'.tr());
    } else {
      _snack(
        context,
        'saveFailedAll'.tr(),
        actionLabel: 'retry'.tr(),
        onAction: () => _markAll(context, ref),
      );
    }
  }

  Future<void> _swipe(BuildContext context, WidgetRef ref, Notice n) async {
    final controller = ref.read(noticesControllerProvider.notifier);
    final makeRead = !n.isRead;
    final ok = await controller.setRead(n.id, makeRead);
    if (!context.mounted) return;
    if (ok) {
      _snack(
        context,
        makeRead ? 'markedRead'.tr() : 'markedUnread'.tr(),
        actionLabel: 'undo'.tr(),
        onAction: () => controller.setRead(n.id, !makeRead),
      );
    } else {
      _snack(context, 'saveFailedUnread'.tr());
    }
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(noticesControllerProvider.notifier).refresh();
    if (!ok && context.mounted) _snack(context, 'refreshFailed'.tr());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final unread = ref.watch(unreadCountProvider);
    final isBn = context.locale.languageCode == 'bn';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('appTitle'.tr()),
            if (async.hasValue && unread > 0) ...[
              const SizedBox(width: AppTokens.sm),
              _UnreadBadge(count: unread),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'markAllRead'.tr(),
            icon: const Icon(Icons.done_all),
            onPressed: unread == 0 ? null : () => _markAll(context, ref),
          ),
          TextButton(
            onPressed: () => context.setLocale(
              isBn ? const Locale('en') : const Locale('bn'),
            ),
            child: Text(isBn ? 'EN' : 'বাং'),
          ),
          IconButton(
            tooltip: 'debugTitle'.tr(),
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => showDebugSheet(context),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (async.isLoading && !async.hasValue) {
            return const NoticeSkeletonList();
          }
          if (!async.hasValue) {
            return MessageView(
              icon: Icons.wifi_off_rounded,
              iconColor: context.tokens.danger,
              title: 'errorTitle'.tr(),
              body: 'errorBody'.tr(),
              actionLabel: 'retry'.tr(),
              onAction: () => ref.invalidate(noticesControllerProvider),
            );
          }
          return _Loaded(
            notices: async.requireValue,
            onRefresh: () => _refresh(context, ref),
            onOpen: (n) => _open(context, ref, n),
            onSwipe: (n) => _swipe(context, ref, n),
          );
        },
      ),
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.notices,
    required this.onRefresh,
    required this.onOpen,
    required this.onSwipe,
  });

  final List<Notice> notices;
  final Future<void> Function() onRefresh;
  final void Function(Notice) onOpen;
  final void Function(Notice) onSwipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(statusFilterProvider);
    final category = ref.watch(categoryFilterProvider);
    final expanded = ref.watch(expandedNoticeProvider);
    final unread = ref.watch(unreadCountProvider);

    final visible = [
      for (final n in notices)
        if ((status == NoticeFilter.all || !n.isRead || n.id == expanded) &&
            (category == null || n.category == category))
          n,
    ];

    Widget body;
    if (notices.isEmpty) {
      body = MessageView(
        icon: Icons.inbox_outlined,
        title: 'emptyTitle'.tr(),
        body: 'emptyBody'.tr(),
      );
    } else if (visible.isEmpty && status == NoticeFilter.unread) {
      body = MessageView(
        icon: Icons.check_circle_outline,
        title: 'caughtUpTitle'.tr(),
        body: 'caughtUpBody'.tr(),
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppTokens.lg,
          AppTokens.sm,
          AppTokens.lg,
          AppTokens.xl,
        ),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppTokens.md),
        itemBuilder: (context, i) {
          final n = visible[i];
          return _SwipeToToggle(
            key: ValueKey(n.id),
            notice: n,
            onSwipe: () => onSwipe(n),
            child: NoticeCard(
              notice: n,
              expanded: n.id == expanded,
              onTap: () => onOpen(n),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        if (notices.isNotEmpty) ...[_FilterRow(unread: unread), _CategoryRow()],
        Expanded(
          child: RefreshIndicator(onRefresh: onRefresh, child: body),
        ),
      ],
    );
  }
}

class _FilterRow extends ConsumerWidget {
  const _FilterRow({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(statusFilterProvider);
    final notifier = ref.read(statusFilterProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.lg),
      child: Row(
        children: [
          ChoiceChip(
            label: Text('filterAll'.tr()),
            selected: status == NoticeFilter.all,
            onSelected: (_) => notifier.set(NoticeFilter.all),
          ),
          const SizedBox(width: AppTokens.sm),
          ChoiceChip(
            label: Text('${'filterUnread'.tr()} ($unread)'),
            selected: status == NoticeFilter.unread,
            onSelected: (_) => notifier.set(NoticeFilter.unread),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(categoryFilterProvider);
    final notifier = ref.read(categoryFilterProvider.notifier);
    String label(NoticeCategory c) => switch (c) {
      NoticeCategory.classes => 'categoryClasses'.tr(),
      NoticeCategory.exams => 'categoryExams'.tr(),
      NoticeCategory.general => 'categoryGeneral'.tr(),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.lg,
        vertical: AppTokens.sm,
      ),
      child: Row(
        children: [
          FilterChip(
            label: Text('categoryAll'.tr()),
            selected: selected == null,
            onSelected: (_) => notifier.set(null),
          ),
          for (final c in NoticeCategory.values) ...[
            const SizedBox(width: AppTokens.sm),
            FilterChip(
              label: Text(label(c)),
              selected: selected == c,
              onSelected: (_) => notifier.set(selected == c ? null : c),
            ),
          ],
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey(count),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: context.tokens.danger,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'unreadCount'.tr(args: [count.toString()]),
          style: context.text.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Swipe either way to flip read/unread. The card snaps back; the list updates from state.
class _SwipeToToggle extends StatelessWidget {
  const _SwipeToToggle({
    super.key,
    required this.notice,
    required this.onSwipe,
    required this.child,
  });

  final Notice notice;
  final VoidCallback onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget background(Alignment align) => Container(
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.xl),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            notice.isRead ? Icons.mark_email_unread_outlined : Icons.done_all,
            color: context.colors.onPrimaryContainer,
          ),
          const SizedBox(width: AppTokens.sm),
          Text(
            notice.isRead ? 'swipeMarkUnread'.tr() : 'swipeMarkRead'.tr(),
            style: TextStyle(color: context.colors.onPrimaryContainer),
          ),
        ],
      ),
    );

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      background: background(Alignment.centerLeft),
      secondaryBackground: background(Alignment.centerRight),
      confirmDismiss: (_) async {
        onSwipe();
        return false;
      },
      child: child,
    );
  }
}
