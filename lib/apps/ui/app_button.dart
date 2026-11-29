import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_skeleton.dart';
import 'package:lms/apps/ui/app_tokens.dart';

enum AppButtonVariant { filled, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.size = AppSize.medium,
    this.style,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final AppButtonVariant variant;
  final bool isLoading;
  final AppSize size;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final height = AppTokens.buttonHeight(size);
    final horizontal = AppTokens.horizontalPadding(size);
    final buttonStyle = (style ?? const ButtonStyle()).merge(
      ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, height)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: horizontal),
        ),
      ),
    );
    final content =
        isLoading
            ? Semantics(
              label: 'Đang xử lý',
              child: const AppSkeleton(
                width: AppTokens.skeletonButtonWidth,
                height: AppTokens.skeletonButtonHeight,
              ),
            )
            : child;
    return switch (variant) {
      AppButtonVariant.filled => ElevatedButton(
        onPressed: callback,
        style: buttonStyle,
        child: content,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: callback,
        style: buttonStyle,
        child: content,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: callback,
        style: buttonStyle,
        child: content,
      ),
    };
  }
}
