import 'package:flutter/material.dart';

class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.heroTag,
  });
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final Object? heroTag;
  @override
  Widget build(BuildContext context) => FloatingActionButton(
    onPressed: onPressed,
    tooltip: tooltip,
    heroTag: heroTag,
    child: child,
  );
}
