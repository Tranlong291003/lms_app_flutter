import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/lesson_video_progress.dart';
import 'package:lms/cubits/lessons/lesson_detail_cubit.dart';
import 'package:lms/cubits/lessons/lesson_detail_state.dart';
import 'package:lms/cubits/question/question_cubit.dart';
import 'package:lms/models/lesson_model.dart';
import 'package:lms/models/quiz/question_model.dart';
import 'package:lms/models/quiz/quiz_model.dart';
import 'package:lms/repositories/lesson_repository.dart';
import 'package:lms/repositories/question_repository.dart';
import 'package:lms/screens/quiz/components/quiz_navigation.dart';
import 'package:lms/services/base_service.dart';
import 'package:lms/services/question_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _question = QuestionModel(
  questionId: 1,
  quizId: 1,
  question: 'Câu hỏi mẫu',
  options: const ['A', 'B'],
  correctIndex: 0,
  createdAt: DateTime.utc(2026),
);

QuizModel _quiz(List<QuestionModel> questions) => QuizModel(
  quizId: 1,
  title: 'Bài kiểm tra mẫu',
  type: 'trac_nghiem',
  timeLimit: 5,
  attemptLimit: 2,
  creatorUid: 'fixture',
  createdAt: DateTime.utc(2026),
  questions: questions,
);

class _FixtureQuestionRepository extends QuestionRepository {
  _FixtureQuestionRepository() : super(QuestionService());

  int attempts = 0;

  @override
  Future<Map<String, dynamic>> submitQuizResult(
    int quizId,
    String userUid,
    Map<String, int?> answers,
    List<QuestionModel> questions, {
    String? explanation,
  }) async {
    attempts++;
    if (attempts == 1) throw StateError('Mất mạng mô phỏng');
    if (attempts == 2) return {'success': false, 'message': 'Lỗi thử lại'};
    return {'success': true};
  }
}

class _FixtureLessonRepository extends LessonRepository {
  @override
  Future<Lesson> getLessonDetail(int lessonId) async => Lesson(
    lessonId: lessonId,
    courseId: 1,
    title: 'Bài đã xem',
    videoUrl: '',
    order: 1,
    createdAt: DateTime.utc(2026),
    creatorUid: 'fixture',
    isCompleted: true,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Nút hiện skeleton và không nhận chạm khi đang xử lý', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton.label(
            label: 'Lưu',
            isLoading: true,
            onPressed: () => presses++,
          ),
        ),
      ),
    );
    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(ElevatedButton));
    expect(presses, 0);
  });

  test('Chưa có metadata thì không báo bài học đã xem hết', () {
    expect(
      hasReachedLessonCompletion(
        duration: Duration.zero,
        position: Duration.zero,
      ),
      isFalse,
    );
  });

  test('Chỉ hoàn thành khi đạt 90 phần trăm, kể cả video rất ngắn', () {
    const duration = Duration(milliseconds: 500);
    expect(
      hasReachedLessonCompletion(
        duration: duration,
        position: const Duration(milliseconds: 449),
      ),
      isFalse,
    );
    expect(
      hasReachedLessonCompletion(
        duration: duration,
        position: const Duration(milliseconds: 450),
      ),
      isTrue,
    );
  });

  test('Mở lại bài đã hoàn thành giữ trạng thái từ backend', () async {
    final cubit = LessonDetailCubit(
      lessonRepository: _FixtureLessonRepository(),
    );
    addTearDown(cubit.close);
    await cubit.loadLessonDetail(1);
    expect((cubit.state as LessonDetailLoaded).isCompleted, isTrue);
  });

  test('Tải câu hỏi từ danh sách bất biến không làm hỏng đề', () async {
    final repository = _FixtureQuestionRepository();
    final cubit = QuestionCubit(repository);
    addTearDown(cubit.close);
    final questions = List<QuestionModel>.unmodifiable([_question]);
    await cubit.loadQuestionsByQuizId(1, quizInfo: _quiz(questions));
    expect(cubit.state.status, QuestionStatus.loaded);
    expect(cubit.state.questions, questions);
    expect(identical(cubit.state.questions, questions), isFalse);
  });

  test('Nộp thất bại giữ đáp án và cho phép nộp lại thành công', () async {
    final repository = _FixtureQuestionRepository();
    final cubit = QuestionCubit(repository);
    addTearDown(cubit.close);
    await cubit.loadQuestionsByQuizId(1, quizInfo: _quiz([_question]));
    cubit.selectAnswer(0, 1);
    for (var i = 0; i < 2; i++) {
      final result = await cubit.submitQuizResult(1, 'fixture', {'1': 1});
      expect(result['success'], isFalse);
      expect(cubit.state.status, QuestionStatus.loaded);
      expect(cubit.state.userAnswers, [1]);
      expect(cubit.state.isQuizSubmitted, isFalse);
    }
    final retry = await cubit.submitQuizResult(1, 'fixture', {'1': 1});
    expect(retry['success'], isTrue);
    expect(cubit.state.isQuizSubmitted, isTrue);
  });

  testWidgets('Hết giờ ở câu đầu vẫn hiện nút nộp lại khi có lỗi', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizNavigation(
            currentQuestionIndex: 0,
            totalQuestions: 5,
            isTimeUp: true,
            isSubmitted: false,
            submitFailed: true,
            onPrevious: () {},
            onNext: () {},
            onSubmit: () => attempts++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Nộp bài'));
    expect(attempts, 1);
  });

  testWidgets('Điều hướng bài kiểm tra không tràn ở chiều rộng 320', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizNavigation(
            currentQuestionIndex: 0,
            totalQuestions: 5,
            isTimeUp: false,
            isSubmitted: false,
            onPrevious: () {},
            onNext: () {},
            onSubmit: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('Nhập sai mật khẩu hiện tại không xóa phiên đăng nhập', () async {
    final previousOverride = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previousOverride);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response
        ..statusCode = HttpStatus.unauthorized
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'error': 'Mật khẩu hiện tại không đúng'}));
      await request.response.close();
    });

    await BaseService.writeToken('fixture-token');
    await BaseService.writeSession(uid: 'fixture', role: 'user');
    await expectLater(
      BaseService().post(
        'http://127.0.0.1:${server.port}/api/auth/change-password',
      ),
      throwsA(isA<DioException>()),
    );
    expect(await BaseService.readToken(), 'fixture-token');
    expect(await BaseService.readSessionUid(), 'fixture');
  });
}
