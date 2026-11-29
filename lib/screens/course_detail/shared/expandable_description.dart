import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';

/// Màu ngữ nghĩa của theme hiện tại.
AppColors _c(BuildContext context) => AppColors.of(context);

class ExpandableDescription extends StatefulWidget {
  const ExpandableDescription({super.key});

  @override
  State<ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<ExpandableDescription> {
  bool _expanded = false;

  final String _text =
      'Khoá học này sẽ cung cấp cho bạn kiến thức cơ bản đến nâng cao về thiết kế giao diện người dùng và trải nghiệm người dùng. '
      'Bạn sẽ học cách tạo ra các giao diện đẹp mắt, dễ sử dụng và tối ưu cho người dùng.';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          _expanded || _text.length <= 120
              ? _text
              : '${_text.substring(0, 120)}...',
          variant: AppTextVariant.bodyMedium,
          textAlign: TextAlign.justify,
        ),
        if (_text.length > 120)
          AppButton(
            variant: AppButtonVariant.text,
            size: AppSize.small,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: AppText(
              _expanded ? 'Thu gọn' : 'Xem thêm...',
              variant: AppTextVariant.labelLarge,
              style: TextStyle(color: _c(context).info),
            ),
          ),
      ],
    );
  }
}
