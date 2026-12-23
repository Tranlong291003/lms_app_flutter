import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/utils/custom_snackbar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/duration_formatter.dart';
import 'package:lms/apps/utils/youtube_video_player.dart';
import 'package:lms/cubits/lessons/lesson_detail_cubit.dart';
import 'package:lms/cubits/lessons/lesson_detail_state.dart';
import 'package:lms/models/lesson_model.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class LessonDetailScreen extends StatefulWidget {
  final int lessonId;
  final int? courseId;
  final bool isCompleted;

  const LessonDetailScreen({
    super.key,
    required this.lessonId,
    this.courseId,
    this.isCompleted = false,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool isFullScreen = false;
  YoutubePlayerController? _controller;
  String? _currentVideoId;
  bool _hasCompleted = false;
  bool _isStateLoaded = false;
  late final LessonDetailCubit _lessonDetailCubit;
  String get _userUid => context.read<AuthCubit>().state.userId ?? '';

  @override
  void initState() {
    super.initState();
    print('[LessonDetailScreen] ▶️ initState');
    print('[LessonDetailScreen] 📝 LessonId: ${widget.lessonId}');
    if (widget.courseId != null) {
      print('[LessonDetailScreen] 📝 CourseId từ tham số: ${widget.courseId}');
    }
    _lessonDetailCubit = LessonDetailCubit();
    _lessonDetailCubit.stream.listen(_onStateChanged);
    _loadLessonDetail();
  }

  void _onStateChanged(LessonDetailState state) {
    print('[LessonDetailScreen] 📝 State changed: $state');
    if (state is LessonDetailLoaded) {
      setState(() {
        _isStateLoaded = true;
      });
    } else {
      setState(() {
        _isStateLoaded = false;
      });
    }
  }

  void _loadLessonDetail() async {
    print('[LessonDetailScreen] ▶️ Bắt đầu tải chi tiết bài học');
    await _lessonDetailCubit.loadLessonDetail(
      widget.lessonId,
      isCompleted: widget.isCompleted,
    );
    print('[LessonDetailScreen] ✅ Đã gọi loadLessonDetail');
  }

  void _initController(String videoId, {bool autoPlay = false}) {
    if (_controller != null && _currentVideoId == videoId) return;
    print('[LessonDetailScreen] ▶️ Khởi tạo controller cho video: $videoId');

    _controller?.dispose();
    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: autoPlay,
        mute: false,
        enableCaption: false,
        showLiveFullscreenButton: true,
        controlsVisibleAtStart: true,
        useHybridComposition: true,
        forceHD: false,
        hideThumbnail: false,
      ),
    );
    _controller?.addListener(_videoListener);
    _currentVideoId = videoId;
    print('[LessonDetailScreen] ✅ Đã khởi tạo controller thành công');
  }

  void _videoListener() {
    if (_controller == null || !_isStateLoaded) return;

    final duration = _controller!.metadata.duration.inSeconds;
    final currentPosition = _controller!.value.position.inSeconds;
    final progress = (currentPosition / duration * 100).toStringAsFixed(1);

    // In ra tiến độ video mỗi 10%
    if (currentPosition % (duration / 10).round() < 1) {
      print('[LessonDetailScreen] 📊 Tiến độ video: $progress%');
      print(
        '[LessonDetailScreen] 📝 Thời gian hiện tại: $currentPosition giây',
      );
      print('[LessonDetailScreen] 📝 Tổng thời gian: $duration giây');
    }

    // Nếu video đã phát được 90% và chưa đánh dấu hoàn thành
    if (currentPosition >= duration * 0.9 && !_hasCompleted) {
      print('[LessonDetailScreen] 🎯 Video đã phát được $progress%');
      print('[LessonDetailScreen] 📝 Bắt đầu đánh dấu hoàn thành');
      print('[LessonDetailScreen] 📝 LessonId: ${widget.lessonId}');
      print('[LessonDetailScreen] 📝 UserUid: $_userUid');

      // Kiểm tra state trước khi gọi completeLesson
      final state = _lessonDetailCubit.state;
      if (state is LessonDetailLoaded) {
        print('[LessonDetailScreen] ✅ State hợp lệ, đang đánh dấu hoàn thành');

        // Lấy courseId từ lesson
        final courseId = state.lesson.courseId;
        print('[LessonDetailScreen] 📝 CourseId từ lesson: $courseId');

        _hasCompleted = true;
        _lessonDetailCubit.completeLesson(widget.lessonId, _userUid, courseId);
      } else {
        print('[LessonDetailScreen] ⚠️ State không hợp lệ: $state');
        print('[LessonDetailScreen] ⚠️ Không thể đánh dấu hoàn thành');
      }
    }
  }

  void enterFullScreen() {
    setState(() => isFullScreen = true);
    Future.delayed(Duration.zero, () {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });
  }

  void exitFullScreen() {
    setState(() => isFullScreen = false);
    Future.delayed(Duration.zero, () {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
      );
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    _lessonDetailCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScreen(
      safeArea: false,
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar:
          isFullScreen
              ? null
              : AppAppBar(
                title: const AppText(
                  'Chi tiết bài học',
                  variant: AppTextVariant.titleLarge,
                ),
              ),
      body: BlocProvider.value(
        value: _lessonDetailCubit,
        child: BlocBuilder<LessonDetailCubit, LessonDetailState>(
          builder: (context, state) {
            print('[LessonDetailScreen] 📝 Current state: $state');

            if (state is LessonDetailLoading) {
              _isStateLoaded = false;
              return const AppScreenPadding(
                child: AppLoadingState(variant: AppLoadingVariant.courseDetail),
              );
            }

            if (state is LessonDetailError) {
              _isStateLoaded = false;
              return AppErrorState(
                title: 'Không thể tải bài học',
                message: state.message,
                onRetry: _loadLessonDetail,
              );
            }

            if (state is LessonDetailLoaded) {
              _isStateLoaded = true;
              final lesson = state.lesson;
              print('[LessonDetailScreen] 📝 Loaded lesson: ${lesson.title}');

              if (lesson.videoId != null && lesson.videoId!.isNotEmpty) {
                _initController(lesson.videoId!);
              }

              if (isFullScreen) {
                return Container(
                  color: Colors.black,
                  alignment: Alignment.center,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: YoutubeVideoPlayer(
                      videoId: lesson.videoId ?? '',
                      autoPlay: false,
                      onEnterFullScreen: enterFullScreen,
                      onExitFullScreen: exitFullScreen,
                      controller: _controller,
                    ),
                  ),
                );
              }

              return _buildLesson(context, lesson, state.isCompleted);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildLesson(BuildContext context, Lesson lesson, bool isCompleted) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasVideo = lesson.videoId?.isNotEmpty ?? false;
    final duration = lesson.videoDuration?.trim() ?? '';
    final (:body, :links) = splitLessonContent(lesson.content);

    return Column(
      children: [
        // Video nằm ngoài vùng cuộn để học viên vừa xem vừa đọc nội dung.
        if (hasVideo)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: ClipRRect(
              borderRadius: AppRadius.borderLg,
              child: YoutubeVideoPlayer(
                videoId: lesson.videoId!,
                onEnterFullScreen: enterFullScreen,
                onExitFullScreen: exitFullScreen,
                controller: _controller,
              ),
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppText(
                    [
                      'Bài ${lesson.order}',
                      if (duration.isNotEmpty) formatDurationText(duration),
                    ].join(' · '),
                    variant: AppTextVariant.labelLarge,
                    style: TextStyle(color: colorScheme.primary),
                  ),
                  if (isCompleted)
                    const AppStatusChip(
                      label: 'Đã hoàn thành',
                      tone: StatusTone.success,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                lesson.title,
                variant: AppTextVariant.headlineSmall,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (body.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxl),
                const _LessonSectionTitle('Nội dung bài học'),
                SelectableText(
                  body,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    height: 1.6,
                  ),
                ),
              ],
              if (links.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxl),
                const _LessonSectionTitle('Tài liệu tham khảo'),
                for (final link in links)
                  _LessonResourceTile(
                    icon: Icons.link_rounded,
                    title: link.host.replaceFirst('www.', ''),
                    subtitle: 'Mở trong trình duyệt',
                    onTap: () => _openLink(link),
                  ),
              ],
              if (lesson.pdfUrl != null || lesson.slideUrl != null) ...[
                const SizedBox(height: AppSpacing.xxl),
                const _LessonSectionTitle('Tài liệu đính kèm'),
                if (lesson.pdfUrl != null)
                  _LessonResourceTile(
                    icon: Icons.picture_as_pdf_rounded,
                    title: 'Tài liệu PDF',
                    subtitle: 'Mở hoặc tải xuống',
                    onTap: () => _openAttachment(lesson.pdfUrl),
                  ),
                if (lesson.slideUrl != null)
                  _LessonResourceTile(
                    icon: Icons.slideshow_rounded,
                    title: 'Slide bài giảng',
                    subtitle: 'Mở hoặc tải xuống',
                    onTap: () => _openAttachment(lesson.slideUrl),
                  ),
              ],
            ],
          ),
        ),
        _buildBottomBar(context, lesson, isCompleted),
      ],
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    Lesson lesson,
    bool isCompleted,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child:
              isCompleted
                  ? AppButton.label(
                    fullWidth: true,
                    size: AppSize.large,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => Navigator.maybePop(context),
                    label: 'Về danh sách bài học',
                  )
                  : AppButton.label(
                    fullWidth: true,
                    size: AppSize.large,
                    onPressed:
                        () => _lessonDetailCubit.completeLesson(
                          widget.lessonId,
                          _userUid,
                          lesson.courseId,
                        ),
                    icon: const Icon(Icons.check_circle_outline),
                    label: 'Đánh dấu đã hoàn thành',
                  ),
        ),
      ),
    );
  }

  Future<void> _openAttachment(String? path) async {
    final uri = Uri.tryParse(ApiConfig.getImageUrl(path));
    if (uri != null) await _openLink(uri);
  }

  Future<void> _openLink(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Báo chung một thông điệp với trường hợp hệ điều hành từ chối mở.
    }
    if (!opened && mounted) {
      CustomSnackBar.showError(
        context: context,
        message: 'Không mở được tài liệu. Vui lòng thử lại.',
      );
    }
  }
}

/// Tách link đứng riêng một dòng để hiển thị thành mục bấm được; link nằm giữa
/// câu được giữ nguyên cho câu không bị cụt.
///
/// Một số bài cũ lưu xuống dòng dưới dạng hai ký tự `\n`, nên đổi lại trước.
@visibleForTesting
({String body, List<Uri> links}) splitLessonContent(String? content) {
  final text = (content ?? '').replaceAll(r'\n', '\n');
  final pattern = RegExp(
    r'^[^\S\n]*(?:Tài liệu[^:\n]*:)?[^\S\n]*(https?://\S+)[^\S\n]*$',
    multiLine: true,
  );
  final links = <Uri>[];
  final body = text.replaceAllMapped(pattern, (match) {
    final uri = Uri.tryParse(match[1]!);
    if (uri == null || uri.host.isEmpty) return match[0]!;
    links.add(uri);
    return '';
  });
  return (
    body: body.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim(),
    links: links,
  );
}

class _LessonSectionTitle extends StatelessWidget {
  const _LessonSectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: AppText(
      label,
      variant: AppTextVariant.titleMedium,
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
  );
}

class _LessonResourceTile extends StatelessWidget {
  const _LessonResourceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      onTap: onTap,
      child: AppListTile(
        leading: AppSurface(
          padding: const EdgeInsets.all(AppSpacing.sm),
          color: colorScheme.primaryContainer,
          borderRadius: AppRadius.borderSm,
          child: Icon(icon, size: 20, color: colorScheme.onPrimaryContainer),
        ),
        title: AppText(title, variant: AppTextVariant.titleSmall),
        subtitle: AppText(subtitle, variant: AppTextVariant.bodySmall),
        trailing: Icon(
          Icons.open_in_new_rounded,
          size: 18,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
