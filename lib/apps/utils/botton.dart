import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_ui.dart';

// Hàm tạo ElevatedButton với text tùy chỉnh và hành động onPressed tùy chỉnh
Widget botton({
  required BuildContext context,
  required String text,
  required VoidCallback onPressed,
  double? width,
  double height = 50,
}) {
  return SizedBox(
    width: width ?? double.infinity,
    child: AppButton.label(
      onPressed: onPressed,
      label: text,
      style: height == AppTokens.buttonHeight(AppSize.medium)
          ? null
          : ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, height))),
    ),
  );
}
