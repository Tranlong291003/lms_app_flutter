import 'package:lms/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/apps/utils/custom_snackbar.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/cubits/quiz/quiz_cubit.dart';
import 'package:lms/cubits/quiz/quiz_state.dart';
import 'package:lms/models/quiz/quiz_course_model.dart';
import 'package:lms/models/quiz/quiz_model.dart';
import 'package:lms/repositories/quiz_repository.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:lms/screens/quiz/user_quiz_results_screen.dart';
import 'package:lms/services/quiz_service.dart';

/// Màu ngữ nghĩa của theme hiện tại — gọi tại chỗ để không phải khai báo biến
/// trong từng phương thức dựng giao diện.
AppColors _semantic(BuildContext context) => AppColors.of(context);

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late QuizCubit _quizCubit;
  String? _userUid;
  bool _isInitialized = false;
  bool _wasVisible = true;

  // Set để lưu trạng thái mở rộng của các khóa học
  final Set<int> _expandedEnrolledCourses = {};
  final Set<int> _expandedNotEnrolledCourses = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Khởi tạo QuizCubit
    final quizService = QuizService();
    final quizRepository = QuizRepository(quizService);
    _quizCubit = QuizCubit(quizRepository);

    _initUser();
  }

  Future<void> _initUser() async {
    final uid = context.read<AuthCubit>().state.userId;
    if (uid != null && uid.isNotEmpty) {
      setState(() {
        _userUid = uid;
        _isInitialized = true;
      });

      // Gọi API lấy dữ liệu bài kiểm tra
      await _loadQuizzes();
    } else {
      print('QuizListScreen: Người dùng chưa đăng nhập');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  Future<void> _refreshQuizzes() async {
    final uid = _userUid;
    if (uid != null) await _quizCubit.refreshQuizzes(uid);
  }

  Future<void> _loadQuizzes() async {
    if (_userUid != null) {
      await _quizCubit.getQuizzesByUser(_userUid!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Thanh điều hướng giữ sống mọi tab, nên phải nạp lại khi tab được mở;
    // nếu không, khóa học vừa đăng ký sẽ không xuất hiện.
    final isVisible = Visibility.of(context);
    if (isVisible && !_wasVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshQuizzes();
      });
    }
    _wasVisible = isVisible;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quizCubit.close();
    super.dispose();
  }

  // Hàm xử lý khi nhấn nút mở rộng/thu gọn
  void _toggleExpansion(int courseId, bool isEnrolled) {
    setState(() {
      if (isEnrolled) {
        if (_expandedEnrolledCourses.contains(courseId)) {
          _expandedEnrolledCourses.remove(courseId);
        } else {
          _expandedEnrolledCourses.add(courseId);
        }
      } else {
        if (_expandedNotEnrolledCourses.contains(courseId)) {
          _expandedNotEnrolledCourses.remove(courseId);
        } else {
          _expandedNotEnrolledCourses.add(courseId);
        }
      }
    });
  }

  // Kiểm tra khóa học có đang mở rộng không
  bool _isExpanded(int courseId, bool isEnrolled) {
    return isEnrolled
        ? _expandedEnrolledCourses.contains(courseId)
        : _expandedNotEnrolledCourses.contains(courseId);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const AppScreen(body: AppScreenPadding(child: AppLoadingState(variant: AppLoadingVariant.quizzes)));
    }

    if (_userUid == null) {
      return const AppScreen(
        appBar: AppAppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: AppText(
            'Bài kiểm tra',
            variant: AppTextVariant.titleLarge,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: Center(
          child: AppText('Vui lòng đăng nhập để xem bài kiểm tra'),
        ),
      );
    }

    return BlocProvider.value(
      value: _quizCubit,
      child: AppScreen(
        appBar: AppAppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const AppText(
            'Bài kiểm tra',
            variant: AppTextVariant.titleLarge,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            controller: _tabController,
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
            tabs: const [
              Tab(text: 'Tất cả bài kiểm tra'),
              Tab(text: 'Bài đã làm'),
            ],
          ),
        ),
        body: BlocBuilder<QuizCubit, QuizState>(
          builder: (context, state) {
            if (state.status == QuizStatus.loading &&
                state.enrolledCourses.isEmpty) {
              return const AppScreenPadding(child: AppLoadingState(variant: AppLoadingVariant.quizzes));
            }

            if (state.status == QuizStatus.error) {
              return AppErrorState(
                title: 'Không tải được bài kiểm tra',
                message: state.errorMessage,
                onRetry: _loadQuizzes,
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Tất cả bài kiểm tra
                RefreshIndicator(
                  onRefresh: () {
                    BaseService.clearCache();
                    return _quizCubit.refreshQuizzes(_userUid!);
                  },
                  child: _buildEnrolledQuizzes(state.enrolledCourses),
                ),
                // Tab 2: Bài đã làm
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: UserQuizResultsScreen(userUid: _userUid!),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEnrolledQuizzes(List<QuizCourseModel> courses) {
    if (courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.quiz_outlined,
                size: 64,
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 20),
              Text(
                'Bạn chưa có bài kiểm tra nào',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Hãy hoàn thành các bài học để mở khóa và làm bài kiểm tra!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return _buildCourseSection(course, true);
      },
    );
  }

  Widget _buildCourseSection(QuizCourseModel course, bool isEnrolled) {
    final isExpanded = _isExpanded(course.courseId, isEnrolled);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _toggleExpansion(course.courseId, isEnrolled),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color:
                  isEnrolled
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    course.courseTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color:
                          isEnrolled
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  '${course.quizzes.length} bài kiểm tra',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color:
                        isEnrolled
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color:
                      isEnrolled
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          const SizedBox(height: 8),
          ...course.quizzes.map((quiz) => _buildQuizItem(quiz, isEnrolled)),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildQuizItem(QuizModel quiz, bool isEnrolled) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color:
                isEnrolled
                    ? Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.2)
                    : Theme.of(
                      context,
                    ).colorScheme.outline.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          // Quiz chua ghi danh truoc day dat onTap = null nen bam vao khong co
          // phan hoi gi; nguoi dung khong biet vi sao. Gio hien thong bao ro.
          onTap:
              isEnrolled
                  ? () => _navigateToQuizDetail(quiz)
                  : () => CustomSnackBar.showInfo(
                    context: context,
                    message:
                        'Bạn cần ghi danh khoá học trước khi làm bài kiểm tra này.',
                  ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getQuizTypeColor(quiz.type),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        quiz.displayType,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Thời gian: ${quiz.timeLimit} phút',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    if (!isEnrolled)
                      Icon(
                        Icons.lock,
                        size: 16,
                        color: _semantic(context).neutral,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  quiz.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (quiz.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    quiz.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ngày tạo: ${quiz.formattedCreatedAt}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    // Truoc day hien thang `attemptLimit` voi nhan "So lan lam",
                    // nen quiz gioi han 3 lan luon hien "So lan lam: 3" du nguoi
                    // dung chua lam lan nao. Doi nhan cho dung nghia.
                    Text(
                      'Số lần tối đa: ${quiz.attemptLimit}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getQuizTypeColor(String type) {
    switch (type) {
      case 'trac_nghiem':
        return _semantic(context).info;
      case 'tu_luan':
        return _semantic(context).warning;
      default:
        return _semantic(context).neutral;
    }
  }

  void _navigateToQuizDetail(QuizModel quiz) {
    // Xác định màu sắc dựa trên loại quiz
    final Color quizColor = _getQuizTypeColor(quiz.type);

    // Xác định biểu tượng dựa trên loại quiz
    final IconData quizIcon =
        quiz.type == 'trac_nghiem'
            ? Icons.check_circle_outline
            : Icons.edit_note;

    // Chuyển sang màn hình chi tiết quiz
    Navigator.pushNamed(
      context,
      AppRouter.quizDetail,
      arguments: {
        'quizId': quiz.quizId,
        'title': quiz.title,
        'description': quiz.description,
        'duration': quiz.timeLimit,
        'questionCount': quiz.durationType.questionCount,
        'difficulty': quiz.displayType,
        'color': quizColor,
        'icon': quizIcon,
        'quizInfo': quiz,
      },
    );
  }
}
