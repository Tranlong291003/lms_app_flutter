// Chạy fixture local trước; Android Emulator cần adb reverse tcp:18787 tcp:18787.
// flutter test integration_test/platform_audit_test.dart -d <id>
//   --dart-define=API_BASE_URL=http://127.0.0.1:18787
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/main.dart' as app;
import 'package:lms/screens/dashboard/admin/admin_dashboard_screen.dart';
import 'package:lms/screens/dashboard/mentor/mentor_dashboard_screen.dart';
import 'package:lms/screens/mentor_request/mentor_request_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> waitVisible(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 35));
  do {
    await tester.pump(const Duration(milliseconds: 160));
    if (finder.evaluate().isNotEmpty &&
        finder.hitTestable().evaluate().isNotEmpty) {
      expect(tester.takeException(), isNull);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 70));
  } while (DateTime.now().isBefore(deadline));
  fail('Không thấy màn hình hoặc điều khiển: $finder');
}

Future<void> pressTab(WidgetTester tester, String label) async {
  final target = find.descendant(
    of: find.byType(BottomNavigationBar),
    matching: find.text(label),
  );
  await waitVisible(tester, target);
  await tester.tap(target.first);
  await tester.pump(const Duration(milliseconds: 450));
  expect(tester.takeException(), isNull, reason: 'Không văng ở tab $label');
}

Future<void> pushScreen(
  WidgetTester tester,
  String route,
  Finder content, {
  Object? arguments,
}) async {
  final n = tester.state<NavigatorState>(find.byType(Navigator).first);
  n.pushNamed(route, arguments: arguments);
  await waitVisible(tester, content);
  n.pop();
  await tester.pump(const Duration(milliseconds: 450));
  expect(tester.takeException(), isNull);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (ApiConfig.baseUrl != 'http://127.0.0.1:18787') {
    throw StateError('Bộ kiểm thử này chỉ được chạy với fixture loopback.');
  }

  testWidgets(
    'Cài mới: bỏ qua giới thiệu và đăng nhập bằng tài khoản fixture',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await app.main();
      final skip = find.text('Bỏ qua');
      await waitVisible(tester, skip);
      await tester.tap(skip);
      await waitVisible(tester, find.text('Đăng nhập'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('intro_seen'), isTrue);
      await tester.tap(find.text('Đăng nhập').first);
      final fields = find.byType(EditableText);
      await waitVisible(tester, fields.first);
      await tester.enterText(fields.at(0), 'user@mindbridge.invalid');
      await tester.enterText(fields.at(1), 'FixturePassword1!');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 350));
      final submit = find.text('Đăng nhập').first;
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await waitVisible(tester, find.text('Trang chủ'));
    },
  );

  for (final role in ['user', 'mentor', 'admin']) {
    testWidgets('Phiên $role: duyệt thanh tab và màn đúng vai trò', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'intro_seen': true,
        'auth_token': 'qa-fixture-$role',
      });
      await app.main();
      await waitVisible(tester, find.text('Trang chủ'));
      await pressTab(tester, 'Khoá học');
      await pressTab(tester, 'Quiz');
      await pressTab(tester, role == 'user' ? 'Mentor' : 'Dashboard');
      if (role == 'admin') {
        await waitVisible(tester, find.byType(AdminDashboardScreen));
        await waitVisible(tester, find.text('Tổng người dùng'));
        await pushScreen(
          tester,
          AppRouter.adminUsers,
          find.text('Quản lý người dùng'),
        );
        await pushScreen(
          tester,
          AppRouter.adminCategories,
          find.text('Lập trình QA'),
        );
      } else if (role == 'mentor') {
        await waitVisible(tester, find.byType(MentorDashboardScreen));
        await waitVisible(tester, find.text('Khoá học đang dạy'));
        await pushScreen(
          tester,
          AppRouter.mentorCourseManagement,
          find.text('Quản lý khóa học'),
        );
      } else {
        await waitVisible(tester, find.byType(MentorRequestScreen));
        final bar = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(
          bar.items.map((item) => item.label),
          isNot(contains('Dashboard')),
        );
      }
      await pressTab(tester, 'Trang chủ');
      await pushScreen(
        tester,
        AppRouter.notifications,
        find.text('Chưa có thông báo nào'),
      );
      await pushScreen(
        tester,
        AppRouter.courseDetail,
        find.textContaining('599.000'),
        arguments: 253,
      );
    });
  }
}
