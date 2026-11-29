import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_ui.dart';

class QuizFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  const QuizFormDialog({super.key, this.initialData});

  @override
  State<QuizFormDialog> createState() => _QuizFormDialogState();
}

class _QuizFormDialogState extends State<QuizFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _typeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _titleController.text = widget.initialData!['title'] ?? '';
      _typeController.text = widget.initialData!['type'] ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppAlertDialog(
      title: AppText(
        widget.initialData == null ? 'Thêm Quiz' : 'Sửa Quiz',
        variant: AppTextVariant.titleLarge,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Tên Quiz'),
              validator: (v) => v == null || v.isEmpty ? 'Nhập tên quiz' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _typeController,
              decoration: const InputDecoration(labelText: 'Loại Quiz'),
              validator:
                  (v) => v == null || v.isEmpty ? 'Nhập loại quiz' : null,
            ),
          ],
        ),
      ),
      actions: [
        AppButton.label(
          onPressed: () => Navigator.pop(context),
          label: 'Huỷ',
          variant: AppButtonVariant.text,
        ),
        AppButton.label(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, {
                'title': _titleController.text.trim(),
                'type': _typeController.text.trim(),
                'questions': widget.initialData?['questions'] ?? [],
              });
            }
          },
          label: widget.initialData == null ? 'Thêm' : 'Lưu',
        ),
      ],
    );
  }
}
