import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';

/// Thanh tab ghim cố định khi cuộn trong [NestedScrollView] của chi tiết khóa học.
class CourseTabBarDelegate extends SliverPersistentHeaderDelegate {
  CourseTabBarDelegate({required this.backgroundColor});

  final Color backgroundColor;

  static const double _height = 49;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          TabBar(
            dividerColor: colors.outlineVariant.withValues(alpha: 0.4),
            labelColor: colors.primary,
            unselectedLabelColor: colors.onSurfaceVariant,
            indicatorColor: colors.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(text: 'Giới thiệu'),
              Tab(text: 'Bài học'),
              Tab(text: 'Đánh giá'),
            ],
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant CourseTabBarDelegate oldDelegate) =>
      oldDelegate.backgroundColor != backgroundColor;
}
