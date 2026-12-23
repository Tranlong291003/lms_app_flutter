import 'package:flutter_test/flutter_test.dart';
import 'package:lms/apps/utils/lesson_video_progress.dart';
import 'package:lms/cubits/lessons/lesson_detail_cubit.dart';
import 'package:lms/cubits/lessons/lesson_detail_state.dart';
import 'package:lms/models/lesson_model.dart';
import 'package:lms/repositories/lesson_repository.dart';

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
}
