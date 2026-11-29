import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_ui.dart';

Widget SocialLoginButton({
  required BuildContext context,
  required String assetPath,
  String? text,
  required VoidCallback onPressed,
  double width = double.infinity,
  double height = 50,
  Color? finalIconColor,
}) {
  final theme = Theme.of(context);

  return SizedBox(
    width: width,
    height: height,
    child: AppButton(
      variant: AppButtonVariant.outlined,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderLg,
          side: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            assetPath,
            width: 20,
            height: 20,
            color: finalIconColor,
          ),
          if (text != null) ...[
            const SizedBox(width: AppSpacing.md),
            AppText(
              text,
              variant: AppTextVariant.bodyLarge,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ],
        ],
      ),
    ),
  );
}
