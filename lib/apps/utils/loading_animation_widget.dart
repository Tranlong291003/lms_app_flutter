import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_ui.dart';

/// Khối giữ chỗ báo đang tải dùng skeleton.
///
/// Widget này dùng ở hai ngữ cảnh:
///  - phủ giữa màn hình (kích thước 24–48, có nền + đổ bóng)
///  - nhét trong ô vuông nhỏ, ví dụ nút bookmark 24x24
class LoadingIndicator extends StatelessWidget {
  final double size;

  /// Bỏ nền + đổ bóng khi cần nhúng vào chỗ chật.
  final bool plain;

  const LoadingIndicator({super.key, this.size = 24, this.plain = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxAllowed = constraints.hasBoundedHeight && constraints.hasBoundedWidth
            ? constraints.biggest.shortestSide * 0.54
            : double.infinity;
        final rawEffective = size < maxAllowed ? size : maxAllowed;
        final effective = rawEffective > 0 ? rawEffective : 16.0;

        final skeleton = Semantics(
          label: 'Đang tải nội dung',
          child: AppSkeleton.circle(size: effective),
        );

        if (plain || rawEffective <= 0) {
          return Center(child: skeleton);
        }

        return Center(
          child: Container(
            padding: EdgeInsets.all(effective * 0.42),
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? theme.colorScheme.surface.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(effective),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: skeleton,
          ),
        );
      },
    );
  }
}
