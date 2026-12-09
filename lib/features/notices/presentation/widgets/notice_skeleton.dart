import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Pulsing placeholder cards shown while the first load is running.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.onSurface;
    return Semantics(
      label: 'Loading',
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTokens.lg),
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: AppTokens.md),
        itemBuilder: (context, _) => AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final alpha = 0.06 + 0.07 * _pulse.value;
            Widget bar(double w, double h) => Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: base.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(6),
              ),
            );
            return Container(
              padding: const EdgeInsets.all(AppTokens.lg),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(AppTokens.radius),
                border: Border.all(
                  color: context.colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(110, 12),
                  const SizedBox(height: AppTokens.md),
                  bar(double.infinity, 16),
                  const SizedBox(height: AppTokens.sm),
                  bar(180, 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
