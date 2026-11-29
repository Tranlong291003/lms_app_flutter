import 'package:flutter/material.dart';
import 'package:lms/apps/utils/custom_dialog.dart';

/// Hộp thoại xác nhận dùng chung; callback chạy sau khi đóng dialog.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmText,
    required this.onConfirm,
    this.cancelText,
    this.confirmColor,
    this.icon,
    this.onCancel,
  });

  final String title;
  final String content;
  final String confirmText;
  final VoidCallback onConfirm;
  final String? cancelText;
  final Color? confirmColor;
  final IconData? icon;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => CustomDialog(
    title: title,
    content: content,
    confirmText: confirmText,
    onConfirm: onConfirm,
    cancelText: cancelText,
    confirmColor: confirmColor,
    icon: icon,
    onCancel: onCancel,
  );
}
