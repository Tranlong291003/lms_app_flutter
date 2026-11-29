import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms/apps/ui/app_ui.dart';

void main() {
  testWidgets('AppButton khóa thao tác khi đang tải', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            onPressed: () => presses++,
            isLoading: true,
            child: const Text('Lưu'),
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(presses, 0);
  });
}
