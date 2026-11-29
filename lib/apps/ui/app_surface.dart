import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';

/// Bề mặt nội dung lấy màu và bán kính từ theme và token chung.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.borderRadius = AppRadius.borderLg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: borderRadius,
    ),
    child: child,
  );
}
