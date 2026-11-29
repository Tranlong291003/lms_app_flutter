import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';

void main() {
  testWidgets('AppText dùng variant của theme và giữ style bổ sung', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const AppText(
            'Tiêu đề',
            variant: AppTextVariant.titleLarge,
            style: TextStyle(fontStyle: FontStyle.italic),
            maxLines: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final text = tester.widget<Text>(find.text('Tiêu đề'));
      expect(text.style?.fontSize, theme.textTheme.titleLarge?.fontSize);
      expect(text.style?.color, theme.textTheme.titleLarge?.color);
      expect(text.style?.fontStyle, FontStyle.italic);
      expect(text.maxLines, 1);
    }
  });
}
