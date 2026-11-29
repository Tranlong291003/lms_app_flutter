import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_size.dart';

/// Kích thước UI chuẩn; màu và typography lấy từ AppTheme.
abstract final class AppTokens {
  static const double screenContentMaxWidth = 720;
  static double avatarSize(AppSize size) => switch (size) {
    AppSize.small => 32,
    AppSize.medium => AppSizes.avatarSm,
    AppSize.large => AppSizes.avatarLg,
  };
  static const double skeletonTextHeight = 14;
  static const double skeletonAvatarSize = AppSizes.avatarSm;
  static const double skeletonCardHeight = 120;
  static const double skeletonButtonWidth = 48;
  static const double skeletonButtonHeight = 12;
  static double buttonHeight(AppSize size) => switch (size) {
    AppSize.small => 40,
    AppSize.medium => AppSizes.buttonHeight,
    AppSize.large => 56,
  };

  static double horizontalPadding(AppSize size) => switch (size) {
    AppSize.small => AppSpacing.md,
    AppSize.medium => AppSpacing.lg,
    AppSize.large => AppSpacing.xxl,
  };

  static double fieldVerticalPadding(AppSize size) => switch (size) {
    AppSize.small => 10,
    AppSize.medium => AppSpacing.lg,
    AppSize.large => AppSpacing.xl,
  };

  static double iconSize(AppSize size) => switch (size) {
    AppSize.small => 18,
    AppSize.medium => 24,
    AppSize.large => 28,
  };

  static double cardPadding(AppSize size) => switch (size) {
    AppSize.small => AppSpacing.sm,
    AppSize.medium => AppSpacing.lg,
    AppSize.large => AppSpacing.xxl,
  };
}
