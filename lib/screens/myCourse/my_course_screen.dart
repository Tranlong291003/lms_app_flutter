import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/cubits/enrolled_courses/enrolled_course_cubit.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:lms/screens/myCourse/my_completed_courses.dart';
import 'package:lms/screens/myCourse/my_ongoing_courses.dart';

class MyCourseScreen extends StatefulWidget {
  const MyCourseScreen({super.key});

  @override
  State<MyCourseScreen> createState() => _MyCourseScreenState();
}

class _MyCourseScreenState extends State<MyCourseScreen> {
  bool showCircular = false;
  bool _wasVisible = true;
  late EnrolledCourseCubit _enrolledCourseCubit;

  @override
  void initState() {
    super.initState();
    _enrolledCourseCubit = EnrolledCourseCubit();
    _loadEnrolledCourses();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Thanh điều hướng giữ sống mọi tab, nên phải nạp lại khi tab được mở;
    // nếu không, khóa học vừa đăng ký sẽ không xuất hiện.
    final isVisible = Visibility.of(context);
    if (isVisible && !_wasVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadEnrolledCourses();
      });
    }
    _wasVisible = isVisible;
  }

  @override
  void dispose() {
    _enrolledCourseCubit.close();
    super.dispose();
  }

  void _loadEnrolledCourses() {
    final uid = context.read<AuthCubit>().state.userId;
    if (uid != null && uid.isNotEmpty) {
      _enrolledCourseCubit.loadEnrolledCourses(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _enrolledCourseCubit,
      child: DefaultTabController(
        length: 2,
        child: AppScreen(
          appBar: AppAppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: const AppText(
              'Khoá học của tôi',
              variant: AppTextVariant.titleLarge,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            bottom: TabBar(
              dividerColor: Colors.transparent,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
              labelStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              unselectedLabelStyle: Theme.of(context).textTheme.titleMedium,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  width: 3,
                  color: Theme.of(context).colorScheme.primary,
                ),
                insets: EdgeInsets.zero,
              ),
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [Tab(text: 'Đang học'), Tab(text: 'Đã hoàn thành')],
            ),
          ),
          body: ScrollConfiguration(
            behavior: const MaterialScrollBehavior().copyWith(
              overscroll: false,
            ),
            child: TabBarView(
              children: [
                MyOngoingCoursesScreen(
                  showCircular: showCircular,
                  enrolledCourseCubit: _enrolledCourseCubit,
                ),
                MyCompletedCoursesScreen(
                  showCircular: showCircular,
                  enrolledCourseCubit: _enrolledCourseCubit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
