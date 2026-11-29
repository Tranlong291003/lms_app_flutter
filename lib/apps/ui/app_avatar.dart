import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_tokens.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.child,
    this.image,
    this.size = AppSize.medium,
    this.backgroundColor,
  });
  final Widget? child;
  final ImageProvider? image;
  final AppSize size;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: AppTokens.avatarSize(size) / 2,
    backgroundImage: image,
    backgroundColor: backgroundColor,
    child: child,
  );
}
