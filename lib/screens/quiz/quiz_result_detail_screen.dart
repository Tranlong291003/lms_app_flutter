import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/json_parse.dart';
import 'package:lms/cubits/quiz/quiz_cubit.dart';
import 'package:lms/models/quiz/quiz_result_model.dart';
import 'package:lms/repositories/question_repository.dart';
import 'package:lms/services/question_service.dart';

class QuizResultDetailScreen extends StatelessWidget {
  const QuizResultDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final resultId = args != null ? asIntOrNull(args['resultId']) : null;
    if (resultId == null) {
      return const AppScreen(
        appBar: AppAppBar(title: AppText('Kết quả kiểm tra', variant: AppTextVariant.titleLarge)),
        body: Center(child: AppText('Không tìm thấy kết quả.')),
      );
    }
    return BlocProvider(
      create:
          (_) =>
              QuizResultCubit(QuestionRepository(QuestionService()))
                ..fetchQuizResult(resultId),
      child: const _QuizResultDetailView(),
    );
  }
}

class _QuizResultDetailView extends StatelessWidget {
  const _QuizResultDetailView();

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      appBar: const AppAppBar(title: AppText('Kết quả kiểm tra', variant: AppTextVariant.titleLarge)),
      body: BlocBuilder<QuizResultCubit, QuizResultState>(
        builder: (context, state) {
          if (state is QuizResultLoading) {
            return const AppScreenPadding(
              child: AppLoadingState(child: _QuizResultSkeleton()),
            );
          }
          if (state is QuizResultError) {
            return Center(child: AppText(state.message));
          }
          if (state is! QuizResultLoaded) return const SizedBox.shrink();
          final result = state.result;
          final questions = result.detailedResults;
          final theme = Theme.of(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTokens.screenContentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ResultSummary(result: result),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      'Chi tiết bài làm',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Xem lại câu trả lời và đáp án đúng',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (questions.isEmpty)
                      const AppEmptyState(
                        title: 'Không có dữ liệu câu hỏi',
                        icon: Icons.quiz_outlined,
                      )
                    else
                      ...questions.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                          child: _QuestionCard(
                            index: entry.key,
                            question: entry.value as Map<String, dynamic>,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.result});
  final QuizResultModel result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderRadius: AppRadius.borderXl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: .12),
                  borderRadius: AppRadius.borderMd,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KẾT QUẢ CỦA BẠN',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${result.score.toStringAsFixed(1)} điểm',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Tổng số câu: ${result.totalQuestions}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  value: result.correctAnswers,
                  label: 'Đúng',
                  color: colors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _Stat(
                  value: result.incorrectAnswers,
                  label: 'Sai',
                  color: colors.error,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _Stat(
                  value: result.unansweredQuestions,
                  label: 'Chưa trả lời',
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});
  final int value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: AppRadius.borderMd,
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.index, required this.question});
  final int index;
  final Map<String, dynamic> question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final options = (question['options'] as List<dynamic>).cast<String>();
    final selected = question['user_answer'];
    final correct = question['correct_answer'];
    final hasAnswer =
        selected is int && selected >= 0 && selected < options.length;
    final isCorrect = question['is_correct'] == true;
    final color =
        isCorrect
            ? colors.success
            : (hasAnswer ? colors.error : theme.colorScheme.onSurfaceVariant);
    final status =
        isCorrect
            ? 'Trả lời đúng'
            : (hasAnswer ? 'Trả lời sai' : 'Chưa trả lời');
    final explanation = question['explanation'];
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CÂU ${index + 1}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .8,
                  ),
                ),
              ),
              Icon(
                isCorrect
                    ? Icons.check_circle_outline
                    : (hasAnswer ? Icons.cancel_outlined : Icons.help_outline),
                size: 18,
                color: color,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  status,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${question['question']}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...options.asMap().entries.map((entry) {
            final isRight = entry.key == correct;
            final isSelected = entry.key == selected;
            final optionColor =
                isRight
                    ? colors.success
                    : (isSelected
                        ? colors.error
                        : theme.colorScheme.onSurfaceVariant);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color:
                      (isRight || isSelected)
                          ? optionColor.withValues(alpha: .09)
                          : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: .45),
                  borderRadius: AppRadius.borderMd,
                  border: Border.all(
                    color:
                        (isRight || isSelected)
                            ? optionColor.withValues(alpha: .55)
                            : Colors.transparent,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${String.fromCharCode(65 + entry.key)}.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: optionColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.value,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  isRight || isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                            ),
                          ),
                          if (isRight || isSelected) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              isRight && isSelected
                                  ? 'Đáp án đúng · Bạn đã chọn'
                                  : (isRight ? 'Đáp án đúng' : 'Bạn đã chọn'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: optionColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isRight || isSelected) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        isRight
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 18,
                        color: optionColor,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          if (explanation is String && explanation.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Giải thích',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              explanation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuizResultSkeleton extends StatelessWidget {
  const _QuizResultSkeleton();
  @override
  Widget build(BuildContext context) => const Column(
    children: [
      AppSkeleton.card(height: 180),
      SizedBox(height: AppSpacing.xxl),
      AppSkeleton.text(width: 180),
      SizedBox(height: AppSpacing.md),
      AppSkeleton.card(height: 100),
      SizedBox(height: AppSpacing.md),
      AppSkeleton.card(height: 100),
    ],
  );
}
