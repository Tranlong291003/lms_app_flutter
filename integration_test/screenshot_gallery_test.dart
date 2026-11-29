// Chụp ảnh màn hình phục vụ tài liệu / báo cáo.
//
// Chạy:
//   flutter test integration_test/screenshot_gallery_test.dart -d emulator-5554 \
//     --dart-define=TEST_ADMIN_EMAIL=... --dart-define=TEST_ADMIN_PASSWORD=... \
//     --dart-define=TEST_MENTOR_EMAIL=... --dart-define=TEST_MENTOR_PASSWORD=...
//
// Ảnh lưu tại build/integration_test_screenshots/ (và adb pull nếu cần).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/main.dart' as app;
import 'package:lms/services/auth_service.dart';
import 'package:lms/services/course_service.dart';
import 'package:lms/services/quiz_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _adminEmail = String.fromEnvironment('TEST_ADMIN_EMAIL');
const _adminPassword = String.fromEnvironment('TEST_ADMIN_PASSWORD');
const _mentorEmail = String.fromEnvironment('TEST_MENTOR_EMAIL');
const _mentorPassword = String.fromEnvironment('TEST_MENTOR_PASSWORD');

const _paidCourseId = 253;

Future<void> pumpFor(
  WidgetTester tester, {
  Duration duration = const Duration(seconds: 3),
}) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 45),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Hết thời gian chờ: $finder');
}

Future<void> snap(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String name,
) async {
  await binding.convertFlutterSurfaceToImage();
  await pumpFor(tester, duration: const Duration(milliseconds: 400));
  await binding.takeScreenshot(name);
}

Future<Map<String, dynamic>> registerStudent() async {
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final email = 'screenshot.$stamp@example.com';
  const password = 'Screenshot123!';
  final reg = await AuthService().signUp(
    email: email,
    password: password,
    name: 'Screenshot User',
  );
  expect(reg['access_token'], isNotNull);
  return {'email': email, 'password': password, 'uid': (reg['user'] as Map)['uid']};
}

Future<void> ensureIntroSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('intro_seen', true);
}

Future<void> logoutApi() async {
  await AuthService().logout();
}

Future<void> loginViaApi(String email, String password) async {
  await AuthService().login(email: email, password: password);
}

Future<void> launchFresh(WidgetTester tester) async {
  await ensureIntroSeen();
  app.main();
  await pumpFor(tester, duration: const Duration(seconds: 5));
}

Future<void> enrollCourse(String uid) async {
  await CourseService().registerEnrollment(
    courseId: _paidCourseId,
    userUid: uid,
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  testWidgets('Chụp bộ ảnh màn hình LMS', (tester) async {
    final student = await registerStudent();
    final uid = student['uid'] as String;

    // --- Đăng nhập / Home (light) ---
    await launchFresh(tester);
    await waitFor(tester, find.text('Trang chủ'));
    await snap(binding, tester, '01-home-light');

    // Danh sách khóa học (màn riêng)
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.pushNamed(AppRouter.listCourse);
    await pumpFor(tester, duration: const Duration(seconds: 6));
    await snap(binding, tester, '02-course-list-light');
    await nav.maybePop();
    await pumpFor(tester);

    // Chi tiết khóa học
    nav.pushNamed(AppRouter.courseDetail, arguments: _paidCourseId);
    await pumpFor(tester, duration: const Duration(seconds: 8));
    await snap(binding, tester, '03-course-detail-light');
    await nav.maybePop();
    await pumpFor(tester);

    // Đăng ký khóa để mở bài học + quiz
    try {
      await enrollCourse(uid);
    } catch (_) {
      // Đã đăng ký từ lượt trước — bỏ qua.
    }

    // Mở lại chi tiết → bài học video
    nav.pushNamed(AppRouter.courseDetail, arguments: _paidCourseId);
    await pumpFor(tester, duration: const Duration(seconds: 8));
    final lessonTab = find.text('Bài học');
    if (lessonTab.evaluate().isNotEmpty) {
      await tester.tap(lessonTab.first);
      await pumpFor(tester, duration: const Duration(seconds: 4));
      final lessonTile = find.byType(ListTile);
      if (lessonTile.evaluate().isNotEmpty) {
        await tester.tap(lessonTile.first);
        await pumpFor(tester, duration: const Duration(seconds: 10));
        await snap(binding, tester, '04-lesson-video-light');
        await nav.maybePop();
        await pumpFor(tester);
      }
    }
    await nav.maybePop();
    await pumpFor(tester);

    // Tab Quiz
    final quizTab = find.text('Quiz');
    if (quizTab.evaluate().isNotEmpty) {
      await tester.tap(quizTab.last);
      await pumpFor(tester, duration: const Duration(seconds: 5));
      await snap(binding, tester, '05-quiz-list-light');

      // Mở quiz đầu tiên nếu có
      final quizCard = find.byType(InkWell);
      if (quizCard.evaluate().length > 3) {
        await tester.tap(quizCard.at(3));
        await pumpFor(tester, duration: const Duration(seconds: 5));
        final startBtn = find.textContaining('Bắt đầu');
        if (startBtn.evaluate().isNotEmpty) {
          await tester.tap(startBtn.first);
          await pumpFor(tester, duration: const Duration(seconds: 5));
          await snap(binding, tester, '06-quiz-doing-light');

          // Chọn đáp án đầu tiên mỗi câu rồi nộp
          for (var q = 0; q < 20; q++) {
            final choice = find.byType(ChoiceChip);
            if (choice.evaluate().isEmpty) break;
            await tester.tap(choice.first);
            await pumpFor(tester, duration: const Duration(milliseconds: 400));
            final next = find.text('Câu tiếp');
            if (next.evaluate().isNotEmpty) {
              await tester.tap(next);
              await pumpFor(tester, duration: const Duration(milliseconds: 500));
            } else {
              break;
            }
          }
          final submit = find.textContaining('Nộp bài');
          if (submit.evaluate().isNotEmpty) {
            await tester.tap(submit.first);
            await pumpFor(tester);
            final confirm = find.text('Xác nhận');
            if (confirm.evaluate().isNotEmpty) {
              await tester.tap(confirm);
              await pumpFor(tester, duration: const Duration(seconds: 15));
            }
          }
          await snap(binding, tester, '07-quiz-result-light');
        }
      }
    }

    // Kết quả chi tiết + giải thích AI (nếu có lượt làm gần nhất)
    final results = await QuizService().getUserQuizResults(uid);
    if (results.isNotEmpty) {
      final resultId = results.first.resultId;
      nav.pushNamed(
        AppRouter.quizResultDetail,
        arguments: {'resultId': resultId},
      );
      await pumpFor(tester, duration: const Duration(seconds: 12));
      await snap(binding, tester, '08-quiz-ai-explanation-light');
      await nav.maybePop();
      await pumpFor(tester);
    }

    // Dark mode qua Profile
    await tester.tap(find.bySemanticsLabel('Mở hồ sơ cá nhân'));
    await pumpFor(tester, duration: const Duration(seconds: 4));
    await tester.scrollUntilVisible(
      find.text('Chế độ tối'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(Switch).first);
    await pumpFor(tester, duration: const Duration(seconds: 2));
    await snap(binding, tester, '09-profile-dark');

    // Home dark
    await tester.tap(find.text('Trang chủ'));
    await pumpFor(tester, duration: const Duration(seconds: 4));
    await snap(binding, tester, '10-home-dark');

    // Đăng xuất → Login
    await tester.tap(find.bySemanticsLabel('Mở hồ sơ cá nhân'));
    await pumpFor(tester);
    await tester.scrollUntilVisible(
      find.text('Đăng xuất'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Đăng xuất'));
    await pumpFor(tester, duration: const Duration(seconds: 2));
    final dialogOk = find.text('Đăng xuất').last;
    if (dialogOk.evaluate().isNotEmpty) {
      await tester.tap(dialogOk);
    }
    await pumpFor(tester, duration: const Duration(seconds: 4));
    await snap(binding, tester, '11-login-light');

    // --- Admin dashboard ---
    if (_adminEmail.isNotEmpty && _adminPassword.isNotEmpty) {
      await loginViaApi(_adminEmail, _adminPassword);
      await launchFresh(tester);
      await waitFor(tester, find.text('Dashboard'));
      await tester.tap(find.text('Dashboard'));
      await pumpFor(tester, duration: const Duration(seconds: 6));
      await snap(binding, tester, '12-admin-dashboard-light');
      await logoutApi();
    }

    // --- Mentor dashboard ---
    if (_mentorEmail.isNotEmpty && _mentorPassword.isNotEmpty) {
      await loginViaApi(_mentorEmail, _mentorPassword);
      await launchFresh(tester);
      await waitFor(tester, find.text('Dashboard'));
      await tester.tap(find.text('Dashboard'));
      await pumpFor(tester, duration: const Duration(seconds: 6));
      await snap(binding, tester, '13-mentor-dashboard-light');
    }
  });
}