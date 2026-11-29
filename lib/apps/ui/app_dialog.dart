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

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool useRootNavigator = true,
  }) => showDialog<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
  );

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

/// Hộp thoại cho nội dung hoặc hành động không phải xác nhận đơn giản.
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.scrollable = false,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final bool scrollable;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: title,
    content: content,
    actions: actions,
    scrollable: scrollable,
  );
}

class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.child,
    this.insetPadding,
    this.shape,
  });

  final Widget child;
  final EdgeInsets? insetPadding;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) =>
      Dialog(insetPadding: insetPadding, shape: shape, child: child);
}

class AppSimpleDialog extends StatelessWidget {
  const AppSimpleDialog({super.key, this.title, this.children});

  final Widget? title;
  final List<Widget>? children;

  @override
  Widget build(BuildContext context) =>
      SimpleDialog(title: title, children: children);
}
