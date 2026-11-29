import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_ui.dart';

import 'question_form_dialog.dart';

/// Màu ngữ nghĩa của theme hiện tại.
AppColors _c(BuildContext context) => AppColors.of(context);

class QuestionListDialog extends StatefulWidget {
  final Map<String, dynamic> quiz;
  const QuestionListDialog({super.key, required this.quiz});

  @override
  State<QuestionListDialog> createState() => _QuestionListDialogState();
}

class _QuestionListDialogState extends State<QuestionListDialog> {
  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();
    questions = List<Map<String, dynamic>>.from(widget.quiz['questions'] ?? []);
  }

  void addQuestion() async {
    final method = await AppDialog.show<String>(
      context: context,
      builder:
          (ctx) => AppSimpleDialog(
            title: const Text('Chọn cách thêm câu hỏi'),
            children: [
              AppListTile(
                onTap: () => Navigator.pop(ctx, 'ai'),
                title: const AppText('Tạo bằng AI'),
              ),
              AppListTile(
                onTap: () => Navigator.pop(ctx, 'manual'),
                title: const AppText('Tự nhập'),
              ),
            ],
          ),
    );
    if (method == 'manual') {
      final result = await AppDialog.show<Map<String, dynamic>>(
        context: context,
        builder: (ctx) => const QuestionFormDialog(),
      );
      if (result != null) {
        setState(() {
          questions.add(result);
          widget.quiz['questions'] = questions;
        });
      }
    } else if (method == 'ai') {
      // TODO: Gọi API AI để sinh câu hỏi
      // Demo: Thêm câu hỏi mẫu
      setState(() {
        questions.add({'question': 'Câu hỏi AI mẫu', 'answer': 'Đáp án'});
        widget.quiz['questions'] = questions;
      });
    }
  }

  void editQuestion(int index) async {
    final result = await AppDialog.show<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => QuestionFormDialog(initialData: questions[index]),
    );
    if (result != null) {
      setState(() {
        questions[index] = result;
        widget.quiz['questions'] = questions;
      });
    }
  }

  void deleteQuestion(int index) async {
    final confirm = await AppDialog.show<bool>(
      context: context,
      builder:
          (ctx) => AppAlertDialog(
            title: const Text('Xác nhận xoá'),
            content: const Text('Bạn có chắc chắn muốn xoá câu hỏi này?'),
            actions: [
              AppButton.label(
                onPressed: () => Navigator.pop(ctx, false),
                label: 'Huỷ',
                variant: AppButtonVariant.text,
              ),
              AppButton(
                onPressed: () => Navigator.pop(ctx, true),
                variant: AppButtonVariant.text,
                child: Text('Xoá', style: TextStyle(color: _c(context).error)),
              ),
            ],
          ),
    );
    if (confirm == true) {
      setState(() {
        questions.removeAt(index);
        widget.quiz['questions'] = questions;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppAlertDialog(
      title: const Text('Danh sách câu hỏi'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  'Câu hỏi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                AppButton.label(
                  icon: const Icon(Icons.add),
                  label: 'Thêm câu hỏi',
                  onPressed: addQuestion,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...questions.asMap().entries.map((entry) {
              final i = entry.key;
              final q = entry.value;
              return AppCard(
                padding: EdgeInsets.zero,
                child: AppListTile(
                  title: Text(q['question'] ?? ''),
                  subtitle: Text(q['answer'] ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => editQuestion(i),
                      ),
                      AppIconButton(
                        icon: Icon(Icons.delete, color: _c(context).error),
                        onPressed: () => deleteQuestion(i),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      actions: [
        AppButton.label(
          onPressed: () => Navigator.pop(context),
          label: 'Đóng',
          variant: AppButtonVariant.text,
        ),
      ],
    );
  }
}
