import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/blocs/user/user_bloc.dart';
import 'package:lms/blocs/user/user_state.dart';
import 'package:lms/screens/dashboard/admin/admin_dashboard_screen.dart';
import 'package:lms/screens/dashboard/mentor/mentor_dashboard_screen.dart';
import 'package:lms/screens/home/home_screen.dart';
import 'package:lms/screens/mentor_request/mentor_request_screen.dart';
import 'package:lms/screens/myCourse/my_course_screen.dart';
import 'package:lms/screens/profile/profile_screen.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';
import 'package:lms/screens/quiz/quiz_list_screen.dart';

class BottomNavigationBarExample extends StatefulWidget {
  const BottomNavigationBarExample({super.key});

  @override
  _BottomNavigationBarExampleState createState() =>
      _BottomNavigationBarExampleState();
}

class _BottomNavigationBarExampleState
    extends State<BottomNavigationBarExample> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Role lấy từ AuthCubit (`/api/auth/me`) — nguồn chân lý duy nhất.
    // `UserBloc` vẫn giữ cho dữ liệu hồ sơ (tên/avatar) nhưng KHÔNG dùng để
    // phân quyền: role ở đó phụ thuộc `GET /api/users/:uid`, có thể thất bại và
    // làm tab Dashboard biến mất.
    final userRole = context.select<AuthCubit, String?>(
          (cubit) => cubit.state.role,
        ) ??
        '';
    final userName = context.select<UserBloc, String>(
      (bloc) =>
          (bloc.state is UserLoaded)
              ? (bloc.state as UserLoaded).user.name
              : '',
    );

    // Xác định dashboardScreen phù hợp
    Widget? dashboardScreen;
    if (userRole == 'admin') {
      dashboardScreen = const AdminDashboardScreen();
    } else if (userRole == 'mentor') {
      dashboardScreen = const MentorDashboardScreen();
    }

    // Build danh sách màn hình
    final screens = <Widget>[
      const HomeScreen(),
      const MyCourseScreen(),
      const QuizListScreen(),
      if (dashboardScreen != null) dashboardScreen,
      const ProfileScreen(),
    ];
    // Thêm màn hình đăng ký mentor nếu là user
    if (userRole == 'user') {
      screens.insert(3, const MentorRequestScreen());
    }

    // Build danh sách item
    final items = <BottomNavigationBarItem>[
      BottomNavigationBarItem(
        icon: const Icon(Icons.home_outlined),
        activeIcon: const Icon(Icons.home),
        label: 'Trang chủ',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.menu_book_outlined),
        activeIcon: const Icon(Icons.menu_book),
        label: 'Khoá học',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.quiz_outlined),
        activeIcon: const Icon(Icons.quiz),
        label: 'Quiz',
      ),
      if (userRole == 'user')
        BottomNavigationBarItem(
          icon: const Icon(Icons.school_outlined),
          activeIcon: const Icon(Icons.school),
          // Nhãn cũ "Đăng ký Mentor" quá dài nên bị cắt thành "Đăng ký Me..."
          // trên máy hẹp (thanh dưới chia đều cho 5 tab).
          label: 'Mentor',
        ),
      if (dashboardScreen != null)
        BottomNavigationBarItem(
          icon: const Icon(Icons.dashboard_outlined),
          activeIcon: const Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
    ];

    // Clamp index để tránh out-of-bounds khi số tab thay đổi
    final safeIndex = _selectedIndex.clamp(0, screens.length - 1);

    // Nếu là user thì thêm nút tiện ích đăng ký mentor
    final isUser = userRole == 'user';

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: safeIndex,
          onTap: (idx) => setState(() => _selectedIndex = idx),
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurface.withValues(
            alpha: 0.6,
          ),
          selectedFontSize: 14,
          unselectedFontSize: 12,
          selectedLabelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          // Lấy từ theme để khi đổi tông màu app không phải sửa hai nơi.
          // Trước đây hardcode trùng giá trị với AppTheme nên sửa theme sẽ lệch.
          backgroundColor: theme.colorScheme.surface,
          elevation: 0,
          items: items,
        ),
      ),
    );
  }
}
