import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/bookmark_button.dart';
import 'package:lms/cubits/bookmark/bookmark_cubit.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';

class CourseTitle extends StatelessWidget {
  final String title;
  final int courseId;

  const CourseTitle({super.key, required this.title, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userUid = context.read<AuthCubit>().state.userId ?? '';
    final bookmarkCubit = context.read<BookmarkCubit>();

    // Kích thước cố định cho nút bookmark
    const double buttonSize = 24;
    const double containerSize = 40;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        SizedBox(
          width: containerSize,
          height: containerSize,
          child: Center(
            child:
                userUid.isNotEmpty
                    ? BookmarkButton(
                      courseId: courseId,
                      userUid: userUid,
                      size: buttonSize,
                      bookmarkCubit: bookmarkCubit,
                    )
                    : AppIconButton(
                      icon: Icon(
                        Icons.bookmark_border,
                        size: buttonSize,
                        color: theme.colorScheme.outline,
                      ),
                      onPressed: () {
                        AppSnackBar.show(
                          context: context,
                          message: 'Vui lòng đăng nhập để lưu khóa học',
                        );
                      },
                      tooltip: 'Đăng nhập để lưu khóa học',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(buttonSize, buttonSize),
                        maximumSize: const Size(buttonSize, buttonSize),
                        padding: EdgeInsets.zero,
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}
