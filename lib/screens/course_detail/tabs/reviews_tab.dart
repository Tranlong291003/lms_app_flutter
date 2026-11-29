import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/cubits/reviews/review_cubit.dart';
import 'package:lms/cubits/reviews/review_state.dart';
import 'package:lms/models/reivew_model.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';

class ReviewsTab extends StatefulWidget {
  final int courseId;
  final bool hasBottomBar;
  final bool isEnrolled;

  const ReviewsTab({
    super.key,
    required this.courseId,
    this.hasBottomBar = false,
    this.isEnrolled = false,
  });

  @override
  State<ReviewsTab> createState() => _ReviewsTabState();
}

class _ReviewsTabState extends State<ReviewsTab> {
  @override
  void initState() {
    super.initState();
    context.read<ReviewCubit>().loadCourseReviews(widget.courseId);
  }

  void _showReviewDialog(
    BuildContext context, {
    Review? review,
    required ReviewCubit reviewCubit,
  }) {
    final userUid = context.read<AuthCubit>().state.userId ?? '';
    int rating = review?.rating ?? 5;
    final commentController = TextEditingController(
      text: review?.comment ?? '',
    );

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => AppAlertDialog(
                  title: AppText(
                    review == null ? 'Đánh giá khóa học' : 'Chỉnh sửa đánh giá',
                    variant: AppTextVariant.titleLarge,
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return AppIconButton(
                            size: AppSize.large,
                            icon: Icon(
                              index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                              color: AppColors.of(context).warning,
                            ),
                            onPressed: () {
                              setState(() {
                                rating = index + 1;
                              });
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: commentController,
                        decoration: const InputDecoration(
                          labelText: 'Nhận xét của bạn',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                  actions: [
                    AppButton.label(
                      variant: AppButtonVariant.text,
                      onPressed: () => Navigator.pop(context),
                      label: 'Hủy',
                    ),
                    AppButton.label(
                      onPressed: () {
                        if (review == null) {
                          reviewCubit.submitReview(
                            courseId: widget.courseId,
                            userId: userUid,
                            rating: rating,
                            comment: commentController.text,
                          );
                        } else {
                          reviewCubit.updateReview(
                            reviewId: review.reviewId,
                            courseId: widget.courseId,
                            userUid: userUid,
                            rating: rating,
                            comment: commentController.text,
                          );
                        }
                        Navigator.pop(context);
                      },
                      label: review == null ? 'Gửi' : 'Cập nhật',
                    ),
                  ],
                ),
          ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context, {
    required Review review,
    required ReviewCubit reviewCubit,
  }) {
    showDialog(
      context: context,
      builder:
          (context) => AppAlertDialog(
            title: const AppText(
              'Xác nhận xóa',
              variant: AppTextVariant.titleLarge,
            ),
            content: const AppText('Bạn có chắc chắn muốn xóa đánh giá này?'),
            actions: [
              AppButton.label(
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.pop(context),
                label: 'Hủy',
              ),
              AppButton.label(
                variant: AppButtonVariant.destructive,
                onPressed: () {
                  reviewCubit.deleteReview(
                    reviewId: review.reviewId,
                    courseId: widget.courseId,
                    userUid: review.userUid,
                  );
                  Navigator.pop(context);
                },
                label: 'Xóa',
              ),
            ],
          ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userUid = context.read<AuthCubit>().state.userId;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return BlocBuilder<ReviewCubit, ReviewState>(
      builder: (context, state) {
        if (state is ReviewInitial || state is ReviewLoading) {
          return const AppScreenPadding(
            child: AppLoadingState(child: _ReviewsSkeleton()),
          );
        }

        if (state is ReviewError) {
          return AppErrorState(
            title: 'Không thể tải đánh giá',
            message: state.message,
            onRetry: () {
              context.read<ReviewCubit>().loadCourseReviews(widget.courseId);
            },
          );
        }

        if (state is ReviewLoaded) {
          final reviews = state.reviews;
          final userReview = reviews.firstWhere(
            (review) => review.userUid == userUid,
            orElse:
                () => Review(
                  reviewId: -1,
                  courseId: widget.courseId,
                  userUid: '',
                  userName: '',
                  userAvatarUrl: '',
                  rating: 0,
                  comment: '',
                  createdAt: DateTime.now(),
                ),
          );

          if (reviews.isEmpty) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: widget.hasBottomBar ? bottomInset + 80 : bottomInset,
              ),
              child: AppEmptyState(
                icon: Icons.rate_review_outlined,
                title: 'Chưa có đánh giá nào',
                message:
                    widget.isEnrolled
                        ? 'Hãy là người đầu tiên chia sẻ cảm nhận về khoá học này.'
                        : 'Các đánh giá từ học viên đã tham gia sẽ xuất hiện tại đây.',
                actionLabel: widget.isEnrolled ? 'Đánh giá khóa học' : null,
                onAction:
                    widget.isEnrolled
                        ? () => _showReviewDialog(
                          context,
                          reviewCubit: context.read<ReviewCubit>(),
                        )
                        : null,
              ),
            );
          }

          final showReviewButton =
              widget.isEnrolled && userReview.reviewId == -1;
          final listBottomInset =
              widget.hasBottomBar ? 0.0 : bottomInset;
          final headerItems = <Widget>[
            _ReviewSummaryCard(reviews: reviews),
            if (showReviewButton) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton.label(
                fullWidth: true,
                onPressed:
                    () => _showReviewDialog(
                      context,
                      reviewCubit: context.read<ReviewCubit>(),
                    ),
                icon: const Icon(Icons.rate_review_outlined),
                label: 'Viết đánh giá của bạn',
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
          ];

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              listBottomInset + AppSpacing.xl,
            ),
            itemCount: reviews.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: headerItems,
                );
              }

              final review = reviews[index - 1];
              final isCurrentUserReview = review.userUid == userUid;
              final avatarUrl =
                  review.userAvatarUrl.isNotEmpty
                      ? (review.userAvatarUrl.startsWith('http')
                          ? review.userAvatarUrl
                          : ApiConfig.getImageUrl(review.userAvatarUrl))
                      : 'https://www.gravatar.com/avatar/?d=mp';

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.12),
                            backgroundImage: NetworkImage(avatarUrl),
                            onBackgroundImageError: (_, __) {},
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: AppText(
                                        review.userName,
                                        variant: AppTextVariant.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (isCurrentUserReview) ...[
                                      const SizedBox(width: AppSpacing.sm),
                                      const AppStatusChip(
                                        label: 'Của bạn',
                                        tone: StatusTone.info,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Row(
                                  children: [
                                    ...List.generate(5, (starIndex) {
                                      return Icon(
                                        starIndex < review.rating
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        color: AppColors.of(context).warning,
                                        size: 16,
                                      );
                                    }),
                                    const SizedBox(width: AppSpacing.sm),
                                    AppText(
                                      _formatDate(review.createdAt),
                                      variant: AppTextVariant.bodySmall,
                                      style: TextStyle(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isCurrentUserReview)
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showReviewDialog(
                                    context,
                                    review: review,
                                    reviewCubit: context.read<ReviewCubit>(),
                                  );
                                } else if (value == 'delete') {
                                  _showDeleteConfirmation(
                                    context,
                                    review: review,
                                    reviewCubit: context.read<ReviewCubit>(),
                                  );
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 20),
                                          SizedBox(width: 8),
                                          Text('Chỉnh sửa'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 20,
                                            color: AppColors.of(context).error,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Xóa',
                                            style: TextStyle(
                                              color:
                                                  AppColors.of(context).error,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                            ),
                        ],
                      ),
                      if (review.comment.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppText(
                          review.comment,
                          variant: AppTextVariant.bodyMedium,
                          style: const TextStyle(height: 1.45),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _ReviewsSkeleton extends StatelessWidget {
  const _ReviewsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSkeleton.card(height: 112),
        const SizedBox(height: AppSpacing.lg),
        ...List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppSkeleton.avatar(size: 40),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSkeleton.text(width: 140),
                          SizedBox(height: AppSpacing.xs),
                          AppSkeleton.text(width: 96),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                AppSkeleton.text(),
                SizedBox(height: AppSpacing.xs),
                AppSkeleton.text(width: 220),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewSummaryCard extends StatelessWidget {
  const _ReviewSummaryCard({required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final semantic = AppColors.of(context);
    final total = reviews.length;
    final avg =
        total == 0
            ? 0.0
            : reviews.fold<int>(0, (sum, r) => sum + r.rating) / total;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: AppRadius.borderLg,
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                avg.toStringAsFixed(1),
                variant: AppTextVariant.displayLarge,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  return Icon(
                    i < avg.round()
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 16,
                    color: semantic.warning,
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppText(
                '$total đánh giá',
                variant: AppTextVariant.bodySmall,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final star = 5 - index;
                final count = reviews.where((r) => r.rating == star).length;
                final ratio = total == 0 ? 0.0 : count / total;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        child: AppText(
                          '$star',
                          variant: AppTextVariant.labelSmall,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ),
                      Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: semantic.warning,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadius.borderPill,
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 6,
                            backgroundColor: colors.outlineVariant.withValues(
                              alpha: 0.35,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              semantic.warning,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
