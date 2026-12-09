import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/formatters.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  String _categoryLabel() => switch (notice.category) {
    NoticeCategory.classes => 'categoryClasses'.tr(),
    NoticeCategory.exams => 'categoryExams'.tr(),
    NoticeCategory.general => 'categoryGeneral'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final locale = context.locale;
    final unread = !notice.isRead;

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: unread ? tokens.unreadSurface : colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(
          color: unread
              ? tokens.unreadAccent.withValues(alpha: 0.45)
              : colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Accent bar: shape cue for unread, on top of the bold title and "New" label.
              Container(
                width: 5,
                color: unread ? tokens.unreadAccent : Colors.transparent,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (unread) ...[
                            _NewBadge(label: 'newLabel'.tr()),
                            const SizedBox(width: AppTokens.sm),
                          ] else ...[
                            Icon(
                              Icons.done_all,
                              size: 16,
                              color: colors.onSurface.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: AppTokens.xs),
                          ],
                          Expanded(
                            child: Text(
                              '${_categoryLabel()} · ${formatTime(notice.publishedAt, locale)}',
                              style: context.text.labelMedium?.copyWith(
                                color: colors.onSurface.withValues(
                                  alpha: unread ? 0.8 : 0.5,
                                ),
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.expand_more,
                              color: colors.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.sm),
                      Text(
                        notice.title(locale),
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: unread
                              ? FontWeight.w800
                              : FontWeight.w400,
                          color: colors.onSurface.withValues(
                            alpha: unread ? 1 : 0.6,
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: expanded
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  top: AppTokens.sm,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notice.body(locale),
                                      style: context.text.bodyMedium?.copyWith(
                                        height: 1.45,
                                      ),
                                    ),
                                    if (notice.link != null) ...[
                                      const SizedBox(height: AppTokens.md),
                                      ActionChip(
                                        avatar: const Icon(
                                          Icons.attach_file,
                                          size: 18,
                                        ),
                                        label: Text(
                                          '${'attachment'.tr()} · ${Uri.parse(notice.link!).host}',
                                        ),
                                        onPressed: () {},
                                      ),
                                    ],
                                  ],
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      label:
          '${unread ? 'newLabel'.tr() : 'readLabel'.tr()}, ${notice.title(locale)}',
      container: true,
      child: card,
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final accent = context.tokens.unreadAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: context.colors.onPrimary),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
