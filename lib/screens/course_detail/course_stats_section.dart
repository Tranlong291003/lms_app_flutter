import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/course_card.dart' show formatVnd;
import 'package:lms/apps/utils/duration_formatter.dart';

class CourseStatsSection extends StatelessWidget {
  final String category;
  final double? rating;
  final int reviewCount;
  final int enrollmentCount;
  final String duration;
  final int price;
  final int discountPrice;

  const CourseStatsSection({
    super.key,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.enrollmentCount,
    required this.duration,
    required this.price,
    required this.discountPrice,
  });

  /// Khoá học miễn phí khi giá gốc bằng 0.
  bool get isFree => price <= 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppColors.of(context);
    final effectivePrice = discountPrice > 0 ? discountPrice : price;
    final hasDiscount = discountPrice > 0 && price > discountPrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _CategoryChip(label: category),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 20, color: semantic.warning),
                const SizedBox(width: AppSpacing.xs),
                AppText(
                  rating != null
                      ? '${rating!.toStringAsFixed(1)} ($reviewCount đánh giá)'
                      : 'Chưa có đánh giá',
                  variant: AppTextVariant.bodyMedium,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            AppText(
              isFree ? 'Miễn phí' : '${formatVnd(effectivePrice)} đ',
              variant: AppTextVariant.headlineSmall,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isFree ? semantic.success : colors.primary,
              ),
            ),
            if (hasDiscount) ...[
              const SizedBox(width: AppSpacing.sm),
              AppText(
                '${formatVnd(price)} đ',
                variant: AppTextVariant.bodyMedium,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: AppRadius.borderLg,
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatCell(
                  icon: Icons.people_outline_rounded,
                  iconColor: colors.primary,
                  label: '$enrollmentCount học viên',
                ),
              ),
              Container(
                width: 1,
                height: 20,
                color: colors.outlineVariant.withValues(alpha: 0.6),
              ),
              Expanded(
                child: _StatCell(
                  icon: Icons.schedule_rounded,
                  iconColor: semantic.success,
                  label: formatDurationText(duration),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderPill,
      ),
      child: AppText(
        label,
        variant: AppTextVariant.labelMedium,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: colors.primary,
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: AppText(
            label,
            variant: AppTextVariant.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
