import 'package:lms/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/apps/utils/duration_formatter.dart';
import 'package:lms/apps/utils/empty_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/cubits/courses/course_cubit.dart';
import 'package:lms/cubits/enrolled_courses/enrolled_course_cubit.dart';
import 'package:lms/cubits/enrolled_courses/enrolled_course_state.dart';
import 'package:lms/repositories/course_repository.dart';
import 'package:lms/screens/course_detail/course_detail_screen.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:lms/screens/myCourse/course_card_widget.dart';
import 'package:lms/services/course_service.dart';

class MyOngoingCoursesScreen extends StatefulWidget {
  final bool showCircular;
  final EnrolledCourseCubit? enrolledCourseCubit;

  const MyOngoingCoursesScreen({
    super.key,
    required this.showCircular,
    this.enrolledCourseCubit,
  });

  @override
  State<MyOngoingCoursesScreen> createState() => _MyOngoingCoursesScreenState();
}

class _MyOngoingCoursesScreenState extends State<MyOngoingCoursesScreen> {
  late EnrolledCourseCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = widget.enrolledCourseCubit ?? EnrolledCourseCubit();
    if (widget.enrolledCourseCubit == null) {
      _loadEnrolledCourses();
    }
  }

  @override
  void dispose() {
    // Chỉ đóng cubit nếu nó được tạo trong widget này
    if (widget.enrolledCourseCubit == null) {
      _cubit.close();
    }
    super.dispose();
  }

  void _loadEnrolledCourses() {
    final uid = context.read<AuthCubit>().state.userId;
    if (uid != null && uid.isNotEmpty) {
      _cubit.loadEnrolledCourses(uid);
    }
  }

  void _navigateToCourseDetail(BuildContext context, int courseId) {
    // Tạo CourseDetailCubit và chuyển đến màn hình chi tiết khóa học
    final courseDetailCubit = CourseDetailCubit(
      CourseRepository(CourseService()),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => BlocProvider(
              create:
                  (context) => courseDetailCubit..fetchCourseDetail(courseId),
              child: CourseDetailScreen(courseId: courseId),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<EnrolledCourseCubit, EnrolledCourseState>(
        builder: (context, state) {
          if (state is EnrolledCourseLoading) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppLoadingState(
                variant: AppLoadingVariant.enrolledCourses,
              ),
            );
          } else if (state is EnrolledCourseError) {
            return AppErrorState(
              icon: Icons.cloud_off_rounded,
              title: 'Không tải được danh sách khoá học',
              message: state.message,
              actionLabel: 'Thử lại',
              onRetry: _loadEnrolledCourses,
            );
          } else if (state is EnrolledCourseLoaded) {
            if (state.ongoingCourses.isEmpty) {
              return AppEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'Bạn chưa có khoá học nào đang học',
                message: 'Các khoá học bạn đăng ký sẽ xuất hiện ở đây.',
                actionLabel: 'Tìm khoá học',
                onAction:
                    () => Navigator.pushNamed(context, AppRouter.listCourse),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                BaseService.clearCache();
                _loadEnrolledCourses();
              },
              child: ListView.separated(
                physics: const ClampingScrollPhysics(),
                padding: listPaddingWithBottomInset(context),
                itemCount: state.ongoingCourses.length,
                separatorBuilder:
                    (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final course = state.ongoingCourses[index];
                  // Loại bỏ phần trăm progress và tránh chia cho 0
                  // final double percent =
                  //     course.completedLessons / course.totalLessons;

                  return CourseCard(
                    thumbnail: course.thumbnailUrl ?? "",
                    title: course.title,
                    duration: formatDurationText(course.totalDuration),
                    completedLessons: course.completedLessons,
                    totalLessons: course.totalLessons,
                    onTap:
                        () => _navigateToCourseDetail(context, course.courseId),
                  );
                },
              ),
            );
          }

          // Trạng thái chưa xác định: hiện vòng xoay thay vì khung trắng —
          // trước đây trả `SizedBox()` rỗng nên người dùng thấy màn hình trống
          // không biết là đang tải hay đã hỏng.
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: AppLoadingState(variant: AppLoadingVariant.enrolledCourses),
          );
        },
      ),
    );
  }
}
