import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.clipBehavior,
    this.size = AppSize.medium,
  });

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Clip? clipBehavior;
  final AppSize size;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? EdgeInsets.all(AppTokens.cardPadding(size)),
      child: child,
    );
    return Card(
      margin: margin,
      clipBehavior: clipBehavior,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
