import 'package:flutter/material.dart';
import 'package:lms/apps/ui/app_ui.dart';

class CourseAppBar extends StatelessWidget {
  const CourseAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const SliverAppBar(
      pinned: true,
      expandedHeight: 200,
      leading: Padding(
        padding: EdgeInsets.only(left: 8.0),
        child: AppBackButton(),
      ),
      flexibleSpace: const FlexibleSpaceBar(
        background: Image(
          image: NetworkImage(
            'https://vtiacademy.edu.vn/upload/images/cau-lac-bo/thiet-ke-ui-ux-la-gi-tai-sao-nghe-ux-ui-ngay-cang-hot.jpg',
          ),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
