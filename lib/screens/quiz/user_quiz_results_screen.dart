import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/cubits/quiz/quiz_cubit.dart';
import 'package:lms/repositories/quiz_repository.dart';
import 'package:lms/services/quiz_service.dart';

/// Màu ngữ nghĩa của theme hiện tại — gọi tại chỗ để không phải khai báo biến
/// trong từng phương thức dựng giao diện.
AppColors _semantic(BuildContext context) => AppColors.of(context);

class UserQuizResultsScreen extends StatelessWidget {
  final String userUid;
  const UserQuizResultsScreen({super.key, required this.userUid});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocProvider(
      create:
          (_) =>
              QuizResultListCubit(QuizRepository(QuizService()))
                ..fetchUserQuizResults(userUid),
      child: AppScreen(
        body: BlocBuilder<QuizResultListCubit, QuizResultListState>(
          builder: (context, state) {
            if (state is QuizResultListLoading) {
              return const AppScreenPadding(child: AppLoadingState(variant: AppLoadingVariant.quizzes));
            }
            if (state is QuizResultListError) {
              return Center(
                child: Text(
                  state.message,
                  style: TextStyle(color: colorScheme.error),
                ),
              );
            }
            if (state is QuizResultListLoaded) {
              final results = state.results;
              if (results.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_turned_in_outlined,
                          size: 64,
                          color: colorScheme.primary.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Bạn chưa làm bài kiểm tra nào',
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hãy thử sức với các bài kiểm tra để đánh giá kiến thức của bạn!',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final r = results[index];
                  final bool isPassed = r.passed;
                  final String title =
                      (r.title).trim().isNotEmpty ? r.title : 'Bài kiểm tra';
                  final DateTime? submittedAt = r.submittedAt;
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    color: theme.cardColor,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor:
                            isPassed
                                ? _semantic(context).success
                                : _semantic(context).error,
                        child: Text(
                          r.score.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      title: Text(
                        title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (submittedAt != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2, bottom: 2),
                              child: Text(
                                'Ngày làm: ${_formatDateTime(submittedAt)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              isPassed ? 'Trạng thái: Đậu' : 'Trạng thái: Rớt',
                              style: TextStyle(
                                color:
                                    isPassed
                                        ? _semantic(context).success
                                        : _semantic(context).error,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 20),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRouter.quizResultDetail,
                          arguments: {'resultId': r.resultId},
                        );
                      },
                    ),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
