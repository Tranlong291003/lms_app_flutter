import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/custom_snackbar.dart';
import 'package:lms/apps/utils/status_chip.dart';
import 'package:lms/blocs/mentors/mentor_detail_bloc.dart';
import 'package:lms/blocs/mentors/mentors_event.dart';
import 'package:lms/cubits/admin/admin_user_cubit.dart';
import 'package:lms/models/role_model.dart';
import 'package:lms/models/user_model.dart';
import 'package:lms/services/base_service.dart';

/// Màu ngữ nghĩa của theme hiện tại.
AppColors _c(BuildContext context) => AppColors.of(context);

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _searchQuery = '';
  String? _selectedRole;
  static const defaultAvatar = 'https://www.gravatar.com/avatar/?d=mp';
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  bool _justUpdatedRole = false;
  String? _lastUpdatedUserId;
  String? _lastUpdatedRole;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      await context.read<AdminUserCubit>().getAllUsers();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getAvatarUrl(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return defaultAvatar;
    if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
      return avatarUrl;
    }
    return '${ApiConfig.baseUrl}$avatarUrl';
  }

  List<User> _filterUsers(List<User> users) {
    return users.where((user) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          _searchQuery.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.role.toLowerCase().contains(query);

      final matchesRole = _selectedRole == null || user.role == _selectedRole;

      return matchesSearch && matchesRole;
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value.toLowerCase());
  }

  void _showRoleUpdateDialog(User user) {
    final currentRole = Role.getRoleById(user.role);
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder:
          (context) => AppAlertDialog(
            title: Row(
              children: [
                Icon(currentRole.icon, color: currentRole.colorOf(context)),
                const SizedBox(width: 12),
                const AppText(
                  'Cập nhật vai trò',
                  variant: AppTextVariant.titleLarge,
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chọn vai trò mới cho ${user.name}',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                ...Role.availableRoles.map((role) {
                  final isSelected = role.id == currentRole.id;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: isSelected ? 2 : 0,
                    color:
                        isSelected
                            ? role.colorOf(context).withValues(alpha: 0.1)
                            : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color:
                            isSelected
                                ? role.colorOf(context)
                                : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: InkWell(
                      onTap: () async {
                        if (isSelected) return;
                        Navigator.pop(context); // Đóng dialog trước
                        setState(() => _isLoading = true);
                        try {
                          await context.read<AdminUserCubit>().updateUserRole(
                            user.uid,
                            role.id,
                          );
                          _justUpdatedRole = true;
                          _lastUpdatedUserId = user.uid;
                          _lastUpdatedRole = role.id;
                          if (!mounted) return;
                          CustomSnackBar.showSuccess(
                            context: context,
                            message:
                                'Đã cập nhật vai trò cho ${user.name} thành ${role.name}',
                          );
                        } catch (e) {
                          if (!mounted) return;
                          CustomSnackBar.showError(
                            context: context,
                            message: 'Lỗi: ${e.toString()}',
                          );
                        } finally {
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: role
                                    .colorOf(context)
                                    .withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                role.icon,
                                color: role.colorOf(context),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    role.name,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isSelected
                                                  ? role.colorOf(context)
                                                  : null,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    role.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          isSelected
                                              ? role
                                                  .colorOf(context)
                                                  .withValues(alpha: 0.8)
                                              : theme
                                                  .textTheme
                                                  .bodySmall
                                                  ?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: role.colorOf(context),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            actions: [
              AppButton.label(
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: 'Hủy',
              ),
            ],
          ),
    );
  }

  void _toggleUserStatus(User user) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder:
          (dialogContext) => AppAlertDialog(
            title: AppText(
              user.isActive ? 'Vô hiệu hóa người dùng' : 'Kích hoạt người dùng',
              variant: AppTextVariant.titleLarge,
            ),
            content: AppText(
              user.isActive
                  ? 'Bạn có chắc chắn muốn vô hiệu hóa tài khoản của ${user.name}?'
                  : 'Bạn có chắc chắn muốn kích hoạt tài khoản của ${user.name}?',
            ),
            actions: [
              AppButton.label(
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.pop(dialogContext),
                label: 'Hủy',
              ),
              AppButton.label(
                variant:
                    user.isActive
                        ? AppButtonVariant.destructive
                        : AppButtonVariant.tonal,
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  if (!mounted) return;

                  setState(() => _isLoading = true);
                  try {
                    await context.read<AdminUserCubit>().toggleUserStatus(
                      user.uid,
                      status: user.isActive ? 'disabled' : 'active',
                    );

                    if (!mounted) return;
                    if (user.isActive) {
                      CustomSnackBar.showWarning(
                        context: context,
                        message: 'Đã vô hiệu hóa tài khoản của ${user.name}',
                      );
                    } else {
                      CustomSnackBar.showSuccess(
                        context: context,
                        message: 'Đã kích hoạt tài khoản của ${user.name}',
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    CustomSnackBar.showError(
                      context: context,
                      message: 'Lỗi: ${e.toString()}',
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _isLoading = false);
                    }
                  }
                },
                label: user.isActive ? 'Vô hiệu hóa' : 'Kích hoạt',
              ),
            ],
          ),
    );
  }

  void _showFilterBottomSheet() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    AppBottomSheet.show(
      context: context,
      builder: (context) {
        return AppBottomSheet(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Lọc theo vai trò',
                variant: AppTextVariant.titleLarge,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildRoleFilterButton(
                    icon: Icons.people,
                    label: 'Tất cả',
                    color: colorScheme.primary,
                    selected: _selectedRole == null,
                    onTap: () {
                      setState(() => _selectedRole = null);
                      Navigator.pop(context);
                    },
                  ),
                  ...Role.availableRoles.map(
                    (role) => _buildRoleFilterButton(
                      icon: role.icon,
                      label: role.name,
                      color: role.colorOf(context),
                      selected: _selectedRole == role.id,
                      onTap: () {
                        setState(() => _selectedRole = role.id);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
              if (_selectedRole != null) ...[
                const SizedBox(height: 24),
                Center(
                  child: AppButton.label(
                    variant: AppButtonVariant.outlined,
                    onPressed: () {
                      setState(() => _selectedRole = null);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.filter_alt_off),
                    label: 'Xóa bộ lọc',
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      side: BorderSide(color: colorScheme.error),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoleFilterButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : _c(context).neutral,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppScreen(
      safeArea: false,
      appBar: AppSearchAppBar(
        title: 'Quản lý người dùng',
        showSearch: true,
        onSearchChanged: _onSearchChanged,
        showMenu: true,
        showBack: true,
        menuItems: [
          const PopupMenuItem(
            value: 'filter',
            child: Row(
              children: [
                Icon(Icons.filter_list),
                SizedBox(width: 8),
                Text('Lọc theo vai trò'),
              ],
            ),
          ),
          if (_selectedRole != null)
            PopupMenuItem(
              value: 'clear_filter',
              child: Row(
                children: [
                  Icon(Icons.filter_alt_off, color: colorScheme.error),
                  const SizedBox(width: 8),
                  Text(
                    'Xóa bộ lọc',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ],
              ),
            ),
          const PopupMenuItem(
            value: 'refresh',
            child: Row(
              children: [
                Icon(Icons.refresh),
                SizedBox(width: 8),
                Text('Làm mới dữ liệu'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'help',
            child: Row(
              children: [
                Icon(Icons.help_outline),
                SizedBox(width: 8),
                Text('Trợ giúp'),
              ],
            ),
          ),
        ],
        onMenuSelected: (value) {
          switch (value) {
            case 'filter':
              _showFilterBottomSheet();
              break;
            case 'clear_filter':
              setState(() => _selectedRole = null);
              break;
            case 'refresh':
              _fetchUsers();
              break;
            case 'help':
              _showDebugInfo(context);
              break;
          }
        },
      ),
      body: BlocConsumer<AdminUserCubit, AdminUserState>(
        listener: (context, state) {
          if (state is AdminUserError) {
            CustomSnackBar.showError(context: context, message: state.message);
            _justUpdatedRole = false;
            _lastUpdatedUserId = null;
            _lastUpdatedRole = null;
          }
          if (state is AdminUserLoaded && _justUpdatedRole) {
            User? updatedUser;
            try {
              updatedUser = state.users.firstWhere(
                (u) => u.uid == _lastUpdatedUserId,
              );
            } catch (_) {
              updatedUser = null;
            }
            if (updatedUser != null && updatedUser.role == _lastUpdatedRole) {
              CustomSnackBar.showSuccess(
                context: context,
                message: 'Cập nhật vai trò thành công!',
              );
            }
            _justUpdatedRole = false;
            _lastUpdatedUserId = null;
            _lastUpdatedRole = null;
          }
        },
        builder: (context, state) {
          if (state is AdminUserLoading || _isLoading) {
            // Chỉ hiển thị loading indicator ở giữa
            return const AppScreenPadding(
              child: AppLoadingState(variant: AppLoadingVariant.mentors),
            );
          }
          if (state is AdminUserError) {
            return _buildErrorState(state.message, colorScheme, theme);
          }
          if (state is AdminUserLoaded) {
            final filteredUsers = _filterUsers(state.users);
            if (filteredUsers.isEmpty) {
              return _buildEmptyState(theme);
            }
            return RefreshIndicator(
              onRefresh: () async {
                BaseService.clearCache();
                await _fetchUsers();
              },
              child: _buildUserList(filteredUsers),
            );
          }
          return const Center(child: Text('Không có dữ liệu'));
        },
      ),
    );
  }

  Widget _buildUserList(List<User> users) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _buildUserCard(context, user: user);
      },
    );
  }

  Widget _buildErrorState(
    String message,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: colorScheme.error),
          const SizedBox(height: 16),
          Text(
            'Không thể tải dữ liệu',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 24),
          AppButton.label(
            icon: const Icon(Icons.refresh),
            label: 'Thử lại',
            onPressed: _fetchUsers,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            isDark
                ? 'assets/images/empty_dark.png'
                : 'assets/images/empty_light.png',
            width: 120,
            height: 120,
            errorBuilder:
                (context, error, stackTrace) => Icon(
                  Icons.person_off,
                  size: 80,
                  color: _c(context).neutral,
                ),
          ),
          const SizedBox(height: 20),
          Text(
            _selectedRole != null
                ? 'Không tìm thấy người dùng với vai trò ${Role.getRoleById(_selectedRole!).name}'
                : 'Không tìm thấy người dùng nào',
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Thử tìm kiếm với từ khóa khác',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, {required User user}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool isActive = user.isActive;
    final avatarUrl = _getAvatarUrl(user.avatarUrl);
    final role = Role.getRoleById(user.role);

    return InkWell(
      onTap: () => _navigateToUserDetail(user),
      borderRadius: BorderRadius.circular(20),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with border and status dot
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: role.colorOf(context).withValues(alpha: 0.5),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(avatarUrl),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color:
                            isActive
                                ? AppColors.of(context).success
                                : AppColors.of(context).error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme.surface,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (user.bio.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        user.bio,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Dùng `StatusChip` dùng chung: trạng thái vừa có
                        // chấm màu vừa có chữ (trước đây chấm ở avatar là tín
                        // hiệu DUY NHẤT, người khó phân biệt màu sẽ không đọc
                        // được trạng thái), và màu tự đúng theo sáng/tối.
                        StatusChip(
                          label: isActive ? 'Đang hoạt động' : 'Bị khoá',
                          tone:
                              isActive ? StatusTone.success : StatusTone.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIconButton(
                    size: AppSize.small,
                    onPressed: () => _showRoleUpdateDialog(user),
                    icon: Icon(role.icon, color: role.colorOf(context)),
                    tooltip: 'Thay đổi vai trò',
                  ),
                  const SizedBox(height: 8),
                  AppIconButton(
                    size: AppSize.small,
                    onPressed: () => _toggleUserStatus(user),
                    icon: Icon(
                      isActive ? Icons.lock : Icons.lock_open,
                      color:
                          isActive
                              ? colorScheme.error
                              : AppColors.of(context).success,
                    ),
                    tooltip: isActive ? 'Vô hiệu hoá' : 'Kích hoạt',
                  ),
                  const SizedBox(height: 8),
                  AppIconButton(
                    size: AppSize.small,
                    onPressed: () => _confirmDeleteUser(user),
                    icon: Icon(Icons.delete_outline, color: colorScheme.error),
                    tooltip: 'Xoá người dùng',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Xoá người dùng (`DELETE /api/users/delete/:id`, chỉ admin).
  ///
  /// Nếu người dùng còn dữ liệu liên quan (khoá học, đánh giá...) API trả `409`
  /// kèm giải thích; thông điệp đó được hiển thị nguyên văn.
  Future<void> _confirmDeleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AppAlertDialog(
            title: const AppText(
              'Xoá người dùng',
              variant: AppTextVariant.titleLarge,
            ),
            content: AppText(
              'Bạn có chắc muốn xoá "${user.name}"? '
              'Thao tác này không thể hoàn tác.',
            ),
            actions: [
              AppButton.label(
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.pop(ctx, false),
                label: 'Huỷ',
              ),
              AppButton.label(
                variant: AppButtonVariant.destructive,
                onPressed: () => Navigator.pop(ctx, true),
                label: 'Xoá',
              ),
            ],
          ),
    );

    if (confirmed != true || !mounted) return;

    final cubit = context.read<AdminUserCubit>();
    try {
      await cubit.deleteUser(user.uid);
      if (!mounted) return;
      CustomSnackBar.showSuccess(
        context: context,
        message: 'Đã xoá người dùng "${user.name}"',
      );
    } catch (e) {
      if (!mounted) return;
      CustomSnackBar.showError(
        context: context,
        message: extractApiError(e, fallback: 'Không xoá được người dùng'),
      );
    }
  }

  void _navigateToUserDetail(User user) {
    context.read<MentorDetailBloc>().add(GetMentorByUidEvent(user.uid));
    Navigator.pushNamed(
      context,
      AppRouter.adminUserDetail,
      arguments: user.uid,
    );
  }

  void _showDebugInfo(BuildContext context) {
    final state = context.read<AdminUserCubit>().state;
    String stateInfo = 'Current State: ${state.runtimeType}';

    if (state is AdminUserLoaded) {
      stateInfo += '\nLoaded ${state.users.length} users';

      final roleCount = <String, int>{};
      final activeCount = state.users.where((u) => u.isActive).length;

      for (final user in state.users) {
        final role = user.role.toLowerCase();
        roleCount[role] = (roleCount[role] ?? 0) + 1;
      }

      stateInfo += '\n\nThống kê:';
      stateInfo += '\nTổng số: ${state.users.length}';
      stateInfo += '\nĐang hoạt động: $activeCount';
      stateInfo += '\nBị khóa: ${state.users.length - activeCount}';

      roleCount.forEach((role, count) {
        stateInfo += '\n$role: $count';
      });
    } else if (state is AdminUserError) {
      stateInfo += '\nError: ${state.message}';
    }

    showDialog(
      context: context,
      builder:
          (context) => AppAlertDialog(
            title: const AppText(
              'Thông tin trợ giúp',
              variant: AppTextVariant.titleLarge,
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(stateInfo),
                  const Divider(),
                  const AppText(
                    'API Endpoints:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const AppText('GET /api/users - Lấy danh sách người dùng'),
                  // Trước đây ghi PUT; API thực tế dùng PATCH (xem
                  // admin_user_service.dart và tài liệu API mục 3.7).
                  const AppText(
                    'PATCH /api/users/:id/status - Khoá/mở tài khoản',
                  ),
                  const AppText('PUT /api/users/updaterole - Đổi vai trò'),
                ],
              ),
            ),
            actions: [
              AppButton.label(
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.of(context).pop(),
                label: 'Đóng',
              ),
              AppButton.label(
                onPressed: () {
                  Navigator.of(context).pop();
                  _fetchUsers();
                },
                label: 'Làm mới',
              ),
            ],
          ),
    );
  }
}
