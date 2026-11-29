import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/course_card.dart' show formatVnd;
import 'package:lms/cubits/bookmark/bookmark_cubit.dart';
import 'package:lms/cubits/courses/course_cubit.dart';
import 'package:lms/models/courses/course_detail_model.dart';
import 'package:lms/repositories/bookmark_repository.dart';
import 'package:lms/screens/course_detail/course_stats_section.dart';
import 'package:lms/screens/course_detail/course_tab_view.dart';
import 'package:lms/screens/course_detail/course_title.dart';
import 'package:lms/screens/course_detail/enroll_button.dart';
import 'package:lms/screens/course_detail/tabs/about_tab.dart';
import 'package:lms/screens/course_detail/tabs/lessons_tab.dart';
import 'package:lms/screens/course_detail/tabs/reviews_tab.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:lms/services/bookmark_service.dart';
import 'package:lms/services/course_service.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late BookmarkCubit _bookmarkCubit;
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool _showCollapsedHeader = false;
  bool? _isEnrolled;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final uid = context.read<AuthCubit>().state.userId;
    final bookmarkService = BookmarkService();
    final bookmarkRepository = BookmarkRepository(bookmarkService);
    _bookmarkCubit = BookmarkCubit(bookmarkRepository);
    if (uid != null && uid.isNotEmpty) {
      _bookmarkCubit.getBookmarks(uid);
    }
    _scrollController.addListener(_onScroll);
    _loadEnrollmentStatus(uid ?? '');
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 210;
    if (shouldShow != _showCollapsedHeader) {
      setState(() => _showCollapsedHeader = shouldShow);
    }
  }

  Future<void> _loadEnrollmentStatus(String userUid) async {
    if (userUid.isEmpty) {
      if (mounted) setState(() => _isEnrolled = false);
      return;
    }
    try {
      final enrolled = await CourseService().checkEnrollment(
        userUid: userUid,
        courseId: widget.courseId,
      );
      if (mounted) {
        setState(() => _isEnrolled = enrolled);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isEnrolled = false);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _bookmarkCubit.close();
    super.dispose();
  }

  String _formatPriceText(CourseDetail detail) {
    if (detail.price <= 0) return 'Miễn phí';
    final effective =
        detail.discountPrice > 0 ? detail.discountPrice : detail.price;
    return '${formatVnd(effective)} đ';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<CourseDetailCubit, CourseDetailState>(
      builder: (context, state) {
        if (state is CourseDetailError) {
          return AppScreen(
            safeArea: false,
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: const AppSearchAppBar(title: 'Khoá học', showBack: true),
            body: AppErrorState(
              icon: Icons.cloud_off_rounded,
              title: 'Không tải được khoá học',
              message: state.message,
              actionLabel: 'Thử lại',
              onRetry: () {
                final uid = context.read<AuthCubit>().state.userId ?? '';
                setState(() => _isEnrolled = null);
                _loadEnrollmentStatus(uid);
                context.read<CourseDetailCubit>().fetchCourseDetail(
                  widget.courseId,
                );
              },
            ),
          );
        }

        // Chờ cả dữ liệu khóa học lẫn trạng thái đăng ký để nút Đăng ký không
        // hiện lên rồi ẩn đi gây nhấp nháy.
        if (state is CourseDetailLoaded && _isEnrolled != null) {
          final detail = state.detail;
          final userUid = context.read<AuthCubit>().state.userId ?? '';
          final hasBottomBar = _isEnrolled == false;
          final priceText = _formatPriceText(detail);
          final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

          return BlocProvider.value(
            value: _bookmarkCubit,
            child: AppScreen(
              safeArea: false,
              backgroundColor: theme.scaffoldBackgroundColor,
              body: NestedScrollView(
                controller: _scrollController,
                scrollBehavior: const MaterialScrollBehavior().copyWith(
                  overscroll: false,
                ),
                physics: const ClampingScrollPhysics(),
                headerSliverBuilder:
                    (context, innerBoxIsScrolled) => [
                      CourseAppBarDynamic(
                        imageUrl: ApiConfig.getImageUrl(detail.thumbnailUrl),
                        title: detail.title,
                        priceText: priceText,
                        isFree: detail.price <= 0,
                        showCollapsedHeader: _showCollapsedHeader,
                      ),
                      SliverToBoxAdapter(
                        child: _CourseHeaderSection(detail: detail),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: CourseTabBarDelegate(
                          backgroundColor: theme.scaffoldBackgroundColor,
                          controller: _tabController,
                        ),
                      ),
                    ],
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    AboutTab(
                      description: detail.description,
                      instructorName: detail.instructorName,
                      instructorAvatarUrl: detail.instructorAvatarUrl,
                      instructorBio: detail.instructorBio,
                      instructorUid: detail.instructorUid,
                      language: detail.language,
                      tags: detail.tags,
                      level: detail.level,
                      hasBottomBar: hasBottomBar,
                    ),
                    LessonsTab(
                      courseId: detail.courseId,
                      hasBottomBar: hasBottomBar,
                    ),
                    ReviewsTab(
                      courseId: detail.courseId,
                      hasBottomBar: hasBottomBar,
                      isEnrolled: _isEnrolled == true,
                    ),
                  ],
                ),
              ),
              bottomNavigationBar:
                  hasBottomBar
                      ? Container(
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          border: Border(
                            top: BorderSide(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.md,
                          AppSpacing.xl,
                          bottomInset + AppSpacing.md,
                        ),
                        child: EnrollButton(
                          userUid: userUid,
                          courseId: detail.courseId,
                          price: detail.price,
                          discountPrice: detail.discountPrice,
                          onEnrolled: () {
                            if (mounted) setState(() => _isEnrolled = true);
                          },
                        ),
                      )
                      : null,
            ),
          );
        }

        // Đang tải đồng bộ toàn bộ màn hình bằng skeleton sát bố cục thật.
        return AppScreen(
          safeArea: false,
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Stack(
            children: [
              const AppLoadingState(variant: AppLoadingVariant.courseDetail),
              Positioned(
                top: MediaQuery.viewPaddingOf(context).top + 8,
                left: 8,
                child: AppIconButton(
                  size: AppSize.small,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor.withValues(
                        alpha: 0.85,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, size: 16),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CourseAppBarDynamic extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String priceText;
  final bool isFree;
  final bool showCollapsedHeader;

  const CourseAppBarDynamic({
    super.key,
    this.imageUrl,
    required this.title,
    required this.priceText,
    required this.isFree,
    required this.showCollapsedHeader,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppColors.of(context);

    return SliverAppBar(
      pinned: true,
      expandedHeight: 220,
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      leading: AppIconButton(
        size: AppSize.small,
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor.withValues(alpha: 0.85),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: showCollapsedHeader ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !showCollapsedHeader,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    title,
                    variant: AppTextVariant.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: (isFree ? semantic.success : colors.primary)
                        .withValues(alpha: 0.14),
                    borderRadius: AppRadius.borderPill,
                  ),
                  child: AppText(
                    priceText,
                    variant: AppTextVariant.labelMedium,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isFree ? semantic.success : colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          top: true,
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl != null && imageUrl!.isNotEmpty)
                Image.network(
                  ApiConfig.getImageUrl(imageUrl),
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Container(
                        color: theme.scaffoldBackgroundColor,
                        child: Icon(
                          Icons.broken_image,
                          size: 60,
                          color: colors.primary,
                        ),
                      ),
                )
              else
                Container(
                  color: theme.scaffoldBackgroundColor,
                  child: Icon(Icons.image, size: 60, color: colors.primary),
                ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseHeaderSection extends StatelessWidget {
  final CourseDetail detail;
  const _CourseHeaderSection({required this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CourseTitle(title: detail.title, courseId: detail.courseId),
          const SizedBox(height: AppSpacing.lg),
          CourseStatsSection(
            category: detail.categoryName,
            rating: detail.avgRating,
            reviewCount: detail.reviewCount,
            enrollmentCount: detail.enrollmentCount,
            duration: detail.totalVideoDuration,
            price: detail.price,
            discountPrice: detail.discountPrice,
          ),
        ],
      ),
    );
  }
}
