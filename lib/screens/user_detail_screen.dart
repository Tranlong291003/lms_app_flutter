// lib/screens/listMentor/mentor_detail_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/blocs/mentors/mentor_detail_bloc.dart';
import 'package:lms/blocs/mentors/mentors_event.dart';
import 'package:lms/blocs/mentors/mentors_state.dart';
import 'package:shimmer/shimmer.dart';

/// Màn hình chi tiết Mentor, chỉ cần truyền UID
class UserDetailScreen extends StatefulWidget {
  final String uid;
  const UserDetailScreen({super.key, required this.uid});

  @override
  _UserDetailScreenState createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MentorDetailBloc>().add(GetMentorByUidEvent(widget.uid));
  }

  @override
  Widget build(BuildContext context) {
    final semantic = AppColors.of(context);
    final theme = Theme.of(context);
    final dateFmt = DateFormat('dd MMMM yyyy', 'vi_VN');
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppScreen(
      safeArea: false,
      body: BlocBuilder<MentorDetailBloc, MentorsState>(
        builder: (context, state) {
          if (state is MentorsLoading) {
            return const AppLoadingState(child: _MentorDetailSkeleton());
          } else if (state is MentorsLoaded) {
            final mentor = state.mentors.first;
            final avatarUrl =
                mentor.avatarUrl.isNotEmpty
                    ? ApiConfig.getImageUrl(mentor.avatarUrl)
                    : null;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // App Bar with background and avatar
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  stretch: true,
                  backgroundColor: colorScheme.surface,
                  leading: Container(
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color:
                          isDark
                              ? Colors.black.withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: AppIconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Gradient background
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.primary.withValues(alpha: 0.8),
                                colorScheme.primary,
                                Color.alphaBlend(Colors.white.withValues(alpha: 0.15), colorScheme.primary),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                        // Overlay pattern for visual interest
                        Opacity(
                          opacity: 0.05,
                          child: Image.network(
                            'https://www.transparenttextures.com/patterns/cubes.png',
                            repeat: ImageRepeat.repeat,
                          ),
                        ),
                        // Decorative circles for modern design
                        Positioned(
                          top: -50,
                          right: -50,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -80,
                          left: -80,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        // Bottom gradient overlay for text readability
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: 120,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.5),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        // Avatar and name at bottom
                        Positioned(
                          bottom: 24,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              // Avatar with border
                              Hero(
                                tag: 'mentor_avatar_${mentor.uid}',
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 70,
                                    backgroundColor: colorScheme.surface,
                                    child: ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl:
                                            avatarUrl ??
                                            'https://www.gravatar.com/avatar/?d=mp',
                                        width: 140,
                                        height: 140,
                                        fit: BoxFit.cover,
                                        fadeInDuration: Duration.zero,
                                        fadeOutDuration: Duration.zero,
                                        placeholder:
                                            (_, __) => Shimmer.fromColors(
                                              // Màu shimmer lấy từ theme: bộ
                                              // `grey.shade100…900` cố định
                                              // không khớp tông nền app.
                                              baseColor:
                                                  colorScheme.surfaceContainerHighest,
                                              highlightColor:
                                                  colorScheme.surfaceContainerHigh,
                                              child: Container(
                                                width: 140,
                                                height: 140,
                                                color: colorScheme.surface,
                                              ),
                                            ),
                                        errorWidget:
                                            (_, __, ___) => Container(
                                              width: 140,
                                              height: 140,
                                              color:
                                                  colorScheme
                                                      .surfaceContainerHighest,
                                              child: Icon(
                                                Icons.person,
                                                size: 70,
                                                color:
                                                    colorScheme
                                                        .onSurfaceVariant,
                                              ),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Name with shadow for readability
                              Text(
                                mentor.name.isNotEmpty
                                    ? mentor.name
                                    : 'Chưa cập nhật tên',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Status badge
                SliverToBoxAdapter(
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            mentor.isActive
                                ? semantic.successContainer
                                : semantic.errorContainer,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color:
                              mentor.isActive
                                  ? semantic.success
                                  : semantic.error,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            mentor.isActive
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined,
                            color:
                                mentor.isActive
                                    ? (isDark
                                        ? semantic.success
                                        : semantic.success)
                                    : semantic.error,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            mentor.isActive
                                ? 'Đang hoạt động'
                                : 'Không hoạt động',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color:
                                  mentor.isActive
                                      ? (isDark
                                          ? semantic.success
                                          : semantic.success)
                                      : semantic.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bio section
                if (mentor.bio.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,

                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              isDark
                                  ? colorScheme.outline.withValues(alpha: 0.1)
                                  : colorScheme.outline.withValues(alpha: 0.05),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.info_outline,
                                  color: colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Giới thiệu',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            mentor.bio,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Information section
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:
                              isDark
                                  ? Colors.black12
                                  : Colors.black.withValues(alpha: 0.05),
                          blurRadius: 3,
                          spreadRadius: 0,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.person_outline,
                                  color: colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Thông tin cá nhân',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                        _InfoItem(
                          icon: Icons.phone_outlined,
                          label: 'Điện thoại',
                          value:
                              mentor.phone.isNotEmpty
                                  ? mentor.phone
                                  : 'Chưa cập nhật',
                        ),
                        _InfoItem(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value:
                              mentor.email.isNotEmpty
                                  ? mentor.email
                                  : 'Chưa cập nhật',
                        ),
                        _InfoItem(
                          icon: Icons.transgender_outlined,
                          label: 'Giới tính',
                          value:
                              mentor.gender.isNotEmpty
                                  ? mentor.gender
                                  : 'Chưa cập nhật',
                        ),
                        _InfoItem(
                          icon: Icons.calendar_today_outlined,
                          label: 'Ngày sinh',
                          value:
                              mentor.birthdate != null
                                  ? dateFmt.format(mentor.birthdate!)
                                  : 'Chưa cập nhật',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                ),

                // Contact button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: AppButton.label(
                      fullWidth: true,
                      size: AppSize.large,
                      // Chưa có tính năng nhắn tin: nút ở trạng thái vô hiệu
                      // hoá kèm nhãn rõ ràng, thay vì bấm được rồi báo
                      // "Chức năng đang được phát triển".
                      onPressed: null,
                      icon: const Icon(Icons.message_outlined),
                      label: 'Liên hệ giảng viên (sắp ra mắt)',
                    ),
                  ),
                ),
              ],
            );
          } else if (state is MentorsError) {
            return AppErrorState(
              title: 'Đã xảy ra lỗi',
              message: state.message,
              onRetry: () {
                context.read<MentorDetailBloc>().add(
                  GetMentorByUidEvent(widget.uid),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

/// Widget hiển thị một mục thông tin cá nhân
class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(indent: 60, height: 1),
      ],
    );
  }
}

class _MentorDetailSkeleton extends StatelessWidget {
  const _MentorDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 300,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary.withValues(alpha: 0.8),
                        colors.primary,
                        Color.alphaBlend(
                          Colors.white.withValues(alpha: 0.15),
                          colors.primary,
                        ),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -80,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Positioned(
                top: AppSpacing.lg,
                left: AppSpacing.sm,
                child: AppSkeleton.circle(size: 48),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 120,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.xl,
                child: Column(
                  children: [
                    Container(
                      width: 148,
                      height: 148,
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const AppSkeleton.avatar(size: 140),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const AppSkeleton.text(width: 160),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Center(
          child: Padding(
            padding: EdgeInsets.only(top: AppSpacing.md),
            child: AppSkeleton(
              width: 188,
              height: 44,
              borderRadius: AppRadius.borderPill,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.borderXl,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppSkeleton(
                      width: 40,
                      height: 40,
                      borderRadius: AppRadius.borderMd,
                    ),
                    SizedBox(width: AppSpacing.md),
                    AppSkeleton.text(width: 112),
                  ],
                ),
                SizedBox(height: AppSpacing.lg),
                AppSkeleton.text(),
                SizedBox(height: AppSpacing.sm),
                AppSkeleton.text(width: 220),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.borderXl,
            ),
            child: const Column(
              children: [
                Row(
                  children: [
                    AppSkeleton(
                      width: 40,
                      height: 40,
                      borderRadius: AppRadius.borderMd,
                    ),
                    SizedBox(width: AppSpacing.md),
                    AppSkeleton.text(width: 150),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                Divider(),
                _MentorInfoSkeletonRow(),
                Divider(indent: 60, height: 1),
                _MentorInfoSkeletonRow(),
                Divider(indent: 60, height: 1),
                _MentorInfoSkeletonRow(),
                Divider(indent: 60, height: 1),
                _MentorInfoSkeletonRow(),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          child: AppSkeleton.card(height: AppSizes.buttonHeight),
        ),
      ],
    );
  }
}

class _MentorInfoSkeletonRow extends StatelessWidget {
  const _MentorInfoSkeletonRow();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSkeleton(
          width: 40,
          height: 40,
          borderRadius: AppRadius.borderMd,
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton.text(width: MediaQuery.sizeOf(context).width * 0.24),
              const SizedBox(height: 6),
              AppSkeleton.text(width: MediaQuery.sizeOf(context).width * 0.45),
            ],
          ),
        ),
      ],
    ),
  );
}
