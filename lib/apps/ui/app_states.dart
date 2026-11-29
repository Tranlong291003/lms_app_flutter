import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_skeleton.dart';
import 'package:lms/apps/utils/empty_state_widget.dart';

enum AppLoadingVariant {
  list,
  courses,
  enrolledCourses,
  mentors,
  notifications,
  settings,
  lessons,
  quizzes,
  dashboard,
  courseDetail,
  quizDetail,
  quizResult,
  profile,
  reviews,
}

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({
    super.key,
    this.itemCount = 3,
    this.variant = AppLoadingVariant.list,
  });

  final int itemCount;
  final AppLoadingVariant variant;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải nội dung',
    liveRegion: true,
    child: ExcludeSemantics(
      child: SingleChildScrollView(child: _buildContent()),
    ),
  );

  Widget _buildContent() {
    switch (variant) {
      case AppLoadingVariant.dashboard:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton.text(width: 160),
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: AppSkeleton.card(height: 100)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: AppSkeleton.card(height: 100)),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: AppSkeleton.card(height: 100)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: AppSkeleton.card(height: 100)),
              ],
            ),
            SizedBox(height: AppSpacing.xxl),
            AppSkeleton.text(width: 140),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 84),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 84),
          ],
        );
      case AppLoadingVariant.courseDetail:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton(
              width: double.infinity,
              height: 220,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: AppSkeleton(width: double.infinity, height: 22)),
                      SizedBox(width: AppSpacing.md),
                      AppSkeleton(width: 28, height: 28),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      AppSkeleton(
                        width: 120,
                        height: 28,
                        borderRadius: AppRadius.borderPill,
                      ),
                      SizedBox(width: AppSpacing.md),
                      AppSkeleton.text(width: 110),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppSkeleton(width: 140, height: 24),
                  SizedBox(height: AppSpacing.lg),
                  AppSkeleton.card(height: 48),
                  SizedBox(height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AppSkeleton.text(width: 72),
                      AppSkeleton.text(width: 72),
                      AppSkeleton.text(width: 72),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl),
                  AppSkeleton.text(width: 100),
                  SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      AppSkeleton.avatar(size: 60),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSkeleton.text(width: 150),
                            SizedBox(height: AppSpacing.sm),
                            AppSkeleton.text(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl),
                  AppSkeleton.card(height: 88),
                ],
              ),
            ),
          ],
        );
      case AppLoadingVariant.quizDetail:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton.text(width: 180),
            SizedBox(height: AppSpacing.lg),
            AppSkeleton.card(height: 100),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 56),
            SizedBox(height: AppSpacing.sm),
            AppSkeleton.card(height: 56),
            SizedBox(height: AppSpacing.sm),
            AppSkeleton.card(height: 56),
          ],
        );
      case AppLoadingVariant.profile:
        return const Column(
          children: [
            AppSkeleton.avatar(size: 96),
            SizedBox(height: AppSpacing.lg),
            AppSkeleton.text(width: 160),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.text(width: 120),
            SizedBox(height: AppSpacing.xxl),
            AppSkeleton.card(height: 56),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 56),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 56),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 100),
          ],
        );
      case AppLoadingVariant.reviews:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSkeleton.card(height: 112),
            const SizedBox(height: AppSpacing.lg),
            ...List.generate(
              itemCount,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppSkeleton.avatar(size: 40),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppSkeleton.text(width: 140),
                              SizedBox(height: AppSpacing.xs),
                              AppSkeleton.text(width: 96),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md),
                    AppSkeleton.text(),
                    SizedBox(height: AppSpacing.xs),
                    AppSkeleton.text(width: 220),
                  ],
                ),
              ),
            ),
          ],
        );
      case AppLoadingVariant.quizResult:
        return const Column(
          children: [
            AppSkeleton.card(height: 180),
            SizedBox(height: AppSpacing.xxl),
            AppSkeleton.text(width: 180),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 100),
            SizedBox(height: AppSpacing.md),
            AppSkeleton.card(height: 100),
          ],
        );
      case AppLoadingVariant.lessons:
        return Builder(
          builder: (context) {
            final outline = Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.45);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                itemCount,
                (_) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.borderLg,
                    border: Border.all(color: outline),
                  ),
                  child: const Row(
                    children: [
                      AppSkeleton.circle(size: 24),
                      SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSkeleton.text(),
                            SizedBox(height: AppSpacing.xs),
                            AppSkeleton.text(width: 80),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      AppSkeleton.circle(size: 28),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      case AppLoadingVariant.quizzes:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            itemCount,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  AppSkeleton(
                    width: 48,
                    height: 48,
                    borderRadius: AppRadius.borderMd,
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeleton.text(),
                        SizedBox(height: AppSpacing.sm),
                        AppSkeleton.text(width: 150),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  AppSkeleton(
                    width: 64,
                    height: 24,
                    borderRadius: AppRadius.borderPill,
                  ),
                ],
              ),
            ),
          ),
        );
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(itemCount, (_) => _buildRow()),
        );
    }
  }

  Widget _buildRow() {
    final isCourse = variant == AppLoadingVariant.courses;
    final isEnrolledCourse = variant == AppLoadingVariant.enrolledCourses;
    final isPerson = variant == AppLoadingVariant.mentors;
    final isSettings = variant == AppLoadingVariant.settings;
    final showLeading =
        isCourse ||
        isEnrolledCourse ||
        isPerson ||
        variant == AppLoadingVariant.list ||
        variant == AppLoadingVariant.notifications;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        children: [
          if (showLeading) ...[
            if (isPerson)
              const AppSkeleton.avatar(size: 60)
            else
              AppSkeleton(
                width: isCourse ? 88 : (isEnrolledCourse ? 64 : 40),
                height: isCourse ? 88 : (isEnrolledCourse ? 64 : 40),
              ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSkeleton.text(),
                const SizedBox(height: AppSpacing.sm),
                const AppSkeleton.text(width: 120),
                if (isEnrolledCourse) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const AppSkeleton(width: double.infinity, height: 8),
                ],
              ],
            ),
          ),
          if (variant == AppLoadingVariant.notifications) ...[
            const SizedBox(width: AppSpacing.sm),
            const AppSkeleton(width: 32, height: 32),
          ],
          if (isSettings) ...[
            const SizedBox(width: AppSpacing.md),
            const AppSkeleton(
              width: 48,
              height: 28,
              borderRadius: AppRadius.borderPill,
            ),
          ],
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.icon = Icons.inbox_outlined,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData icon;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => EmptyStateWidget(
    icon: icon,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.error_outline,
    this.actionLabel,
    this.onRetry,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyStateWidget(
    icon: icon,
    title: title,
    message: message,
    isError: true,
    actionLabel: onRetry == null ? null : (actionLabel ?? 'Thử lại'),
    onAction: onRetry,
  );
}
