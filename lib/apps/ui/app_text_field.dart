import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lms/apps/ui/app_size.dart';
import 'package:lms/apps/ui/app_tokens.dart';

/// Ô nhập liệu dùng cấu hình chung từ InputDecorationTheme.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.autofillHints,
    this.autovalidateMode,
    this.style,
    this.cursorColor,
    this.minLines,
    this.inputFormatters,
    this.onSaved,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.size = AppSize.medium,
  }) : assert(controller == null || initialValue == null);

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool? enabled;
  final bool readOnly;
  final int? maxLines;
  final int? maxLength;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;
  final AutovalidateMode? autovalidateMode;
  final AppSize size;
  final TextStyle? style;
  final Color? cursorColor;
  final int? minLines;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldSetter<String>? onSaved;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    focusNode: focusNode,
    style: style,
    cursorColor: cursorColor,
    minLines: minLines,
    inputFormatters: inputFormatters,
    onSaved: onSaved,
    autofocus: autofocus,
    textCapitalization: textCapitalization,
    decoration: decoration.copyWith(
      contentPadding:
          decoration.contentPadding ??
          EdgeInsets.symmetric(
            horizontal: AppTokens.horizontalPadding(size),
            vertical: AppTokens.fieldVerticalPadding(size),
          ),
    ),
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    obscureText: obscureText,
    enabled: enabled,
    readOnly: readOnly,
    maxLines: maxLines,
    maxLength: maxLength,
    validator: validator,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    onTap: onTap,
    autofillHints: autofillHints,
    autovalidateMode: autovalidateMode,
  );
}
