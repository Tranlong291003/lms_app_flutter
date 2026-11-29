import 'package:flutter/material.dart';
import 'package:lms/apps/utils/custom_snackbar.dart';

enum AppSnackBarTone { success, error, warning, info }

abstract final class AppSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    AppSnackBarTone tone = AppSnackBarTone.info,
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    final show = switch (tone) {
      AppSnackBarTone.success => CustomSnackBar.showSuccess,
      AppSnackBarTone.error => CustomSnackBar.showError,
      AppSnackBarTone.warning => CustomSnackBar.showWarning,
      AppSnackBarTone.info => CustomSnackBar.showInfo,
    };
    show(
      context: context,
      message: message,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }
}
