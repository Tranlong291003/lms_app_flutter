import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_tokens.dart';
import 'package:shimmer/shimmer.dart';

/// Khối giữ chỗ khi nội dung đang được tải.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.borderSm,
    this.shape = BoxShape.rectangle,
  });

  const AppSkeleton.circle({super.key, required double size})
    : width = size,
      height = size,
      borderRadius = null,
      shape = BoxShape.circle;

  const AppSkeleton.text({super.key, this.width = double.infinity})
    : height = AppTokens.skeletonTextHeight,
      borderRadius = AppRadius.borderSm,
      shape = BoxShape.rectangle;

  const AppSkeleton.avatar({
    super.key,
    double size = AppTokens.skeletonAvatarSize,
  }) : width = size,
       height = size,
       borderRadius = null,
       shape = BoxShape.circle;

  const AppSkeleton.card({
    super.key,
    this.width = double.infinity,
    this.height = AppTokens.skeletonCardHeight,
  }) : borderRadius = AppRadius.borderLg,
       shape = BoxShape.rectangle;

  final double width;
  final double height;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle ? borderRadius : null,
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return placeholder;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.surfaceContainerLow,
      child: placeholder,
    );
  }
}
