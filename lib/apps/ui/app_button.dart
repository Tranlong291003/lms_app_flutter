import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_skeleton.dart';
import 'package:lms/apps/ui/app_tokens.dart';

enum AppButtonVariant { filled, tonal, outlined, text, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.size = AppSize.medium,
    this.style,
    this.icon,
    this.fullWidth = false,
  });

  AppButton.label({
    super.key,
    required this.onPressed,
    required String label,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.size = AppSize.medium,
    this.style,
    this.icon,
    this.fullWidth = false,
  }) : child = Text(label);

  final VoidCallback? onPressed;
  final Widget child;
  final AppButtonVariant variant;
  final bool isLoading;
  final AppSize size;
  final ButtonStyle? style;
  final Widget? icon;
  final bool fullWidth;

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
            : icon == null
            ? child
            : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon!,
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: child),
              ],
            );
    final button = switch (variant) {
      AppButtonVariant.filled => ElevatedButton(
        onPressed: callback,
        style: buttonStyle,
        child: content,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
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
      AppButtonVariant.destructive => FilledButton(
        onPressed: callback,
        style: buttonStyle.merge(
          FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
        ),
        child: content,
      ),
    };
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
