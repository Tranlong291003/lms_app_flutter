import 'package:flutter/material.dart';

/// Văn bản dùng kiểu chữ từ theme của ứng dụng.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.variant = AppTextVariant.bodyMedium,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  });

  final String data;
  final AppTextVariant variant;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = switch (variant) {
      AppTextVariant.displayLarge => textTheme.displayLarge,
      AppTextVariant.headlineMedium => textTheme.headlineMedium,
      AppTextVariant.headlineSmall => textTheme.headlineSmall,
      AppTextVariant.titleLarge => textTheme.titleLarge,
      AppTextVariant.titleMedium => textTheme.titleMedium,
      AppTextVariant.titleSmall => textTheme.titleSmall,
      AppTextVariant.bodyLarge => textTheme.bodyLarge,
      AppTextVariant.bodyMedium => textTheme.bodyMedium,
      AppTextVariant.bodySmall => textTheme.bodySmall,
      AppTextVariant.labelLarge => textTheme.labelLarge,
      AppTextVariant.labelMedium => textTheme.labelMedium,
      AppTextVariant.labelSmall => textTheme.labelSmall,
    };
    return Text(
      data,
      style: baseStyle?.merge(style) ?? style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

enum AppTextVariant {
  displayLarge,
  headlineMedium,
  headlineSmall,
  titleLarge,
  titleMedium,
  titleSmall,
  bodyLarge,
  bodyMedium,
  bodySmall,
  labelLarge,
  labelMedium,
  labelSmall,
}
