import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_ui.dart';

class QuizNavigation extends StatelessWidget {
  final int currentQuestionIndex;
  final int totalQuestions;
  final bool isTimeUp;
  final bool isSubmitted;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  /// Lần nộp trước thất bại (thường do mạng) — mở lại nút "Nộp bài" để thử lại
  /// thay vì khoá cứng vì đã hết giờ.
  final bool submitFailed;

  const QuizNavigation({
    super.key,
    required this.currentQuestionIndex,
    required this.totalQuestions,
    required this.isTimeUp,
    required this.isSubmitted,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
    this.submitFailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstQuestion = currentQuestionIndex == 0;
    final isLastQuestion = currentQuestionIndex == totalQuestions - 1;

    final canRetryAfterTimeout = isTimeUp && submitFailed && !isSubmitted;

    return Container(
      padding: const EdgeInsets.all(0),
      color: Colors.transparent,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child:
              canRetryAfterTimeout
                  ? AppButton.label(
                    size: AppSize.small,
                    fullWidth: true,
                    onPressed: onSubmit,
                    icon: const Icon(Icons.check),
                    label: 'Nộp bài',
                  )
                  : Row(
                    children: [
                      Expanded(
                        child: AppButton.label(
                          variant: AppButtonVariant.tonal,
                          size: AppSize.small,
                          onPressed:
                              isFirstQuestion || isTimeUp || isSubmitted
                                  ? null
                                  : onPrevious,
                          icon: const Icon(Icons.arrow_back),
                          label: 'Câu trước',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: AppText(
                          'Câu ${currentQuestionIndex + 1}/$totalQuestions',
                          variant: AppTextVariant.titleMedium,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        child: AppButton.label(
                          size: AppSize.small,
                          onPressed:
                              isTimeUp || isSubmitted
                                  ? null
                                  : (isLastQuestion ? onSubmit : onNext),
                          icon: Icon(
                            isLastQuestion ? Icons.check : Icons.arrow_forward,
                          ),
                          label: isLastQuestion ? 'Nộp bài' : 'Câu tiếp',
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
