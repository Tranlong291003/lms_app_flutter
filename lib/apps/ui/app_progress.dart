import 'package:flutter/material.dart';

/// Tiến độ có giá trị xác định; trạng thái chờ dữ liệu dùng skeleton.
class AppProgress extends StatelessWidget {
  const AppProgress({
    super.key,
    required this.value,
    this.semanticsLabel,
    this.minHeight,
  });
  final double value;
  final String? semanticsLabel;
  final double? minHeight;
  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value,
    semanticsLabel: semanticsLabel,
    minHeight: minHeight,
  );
}
