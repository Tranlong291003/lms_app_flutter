import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_tokens.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.style,
    this.isSelected,
    this.selectedIcon,
    this.size = AppSize.medium,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final ButtonStyle? style;
  final bool? isSelected;
  final Widget? selectedIcon;
  final AppSize size;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: icon,
    onPressed: onPressed,
    tooltip: tooltip,
    style: style,
    isSelected: isSelected,
    selectedIcon: selectedIcon,
    iconSize: AppTokens.iconSize(size),
  );
}
