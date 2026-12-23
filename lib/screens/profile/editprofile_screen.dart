// lib/screens/profile/editprofile_screen.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lms/apps/config/api_config.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/apps/utils/empty_state_widget.dart';
import 'package:lms/blocs/user/user_bloc.dart';
import 'package:lms/blocs/user/user_event.dart';
import 'package:lms/blocs/user/user_state.dart';
import 'package:lms/cubits/notifications/notification_cubit.dart';
import 'package:lms/screens/login/cubit/auth_cubit.dart';

/// Màu ngữ nghĩa của theme hiện tại.
AppColors _c(BuildContext context) => AppColors.of(context);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _phone = '';
  String _bio = '';
  String? _gender;
  DateTime? _birthdate;
  File? _imageFile;
  final _picker = ImagePicker();
  bool _isLoading = false;

  static const List<String> _genderOptions = ['Nam', 'Nữ', 'Khác'];

  Future<void> _pickImage() async {
    final pickerOptions = ['Chụp ảnh mới', 'Chọn từ thư viện', 'Hủy'];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: _c(context).neutral,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ...List.generate(
                pickerOptions.length,
                (index) => ListTile(
                  leading: Icon(
                    index == 0
                        ? Icons.camera_alt
                        : index == 1
                        ? Icons.photo_library
                        : Icons.cancel,
                    color:
                        index == 2
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                  ),
                  title: Text(pickerOptions[index]),
                  onTap: () async {
                    Navigator.pop(context);
                    if (index == 2) return;

                    final source =
                        index == 0 ? ImageSource.camera : ImageSource.gallery;
                    final picked = await _picker.pickImage(
                      source: source,
                      maxWidth: 800,
                      maxHeight: 800,
                      imageQuality: 85,
                    );

                    if (!mounted || picked == null) return;
                    setState(() => _imageFile = File(picked.path));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _pickDate() {
    final now = DateTime.now();
    final initial = _birthdate ?? DateTime(now.year - 18);
    picker.DatePicker.showDatePicker(
      context,
      locale: picker.LocaleType.vi,
      minTime: DateTime(1900),
      maxTime: now,
      currentTime: initial,
      onChanged: (date) {},
      onConfirm: (date) {
        setState(() => _birthdate = date);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dateFmt = DateFormat('dd MMMM yyyy', 'vi_VN');

    return AppScreen(
      safeArea: false,
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const AppAppBar(
        title: AppText('Chỉnh sửa hồ sơ', variant: AppTextVariant.titleLarge),
        centerTitle: true,
      ),
      body: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserUpdateSuccess) {
            setState(() => _isLoading = false);
            final userBloc = context.read<UserBloc>();
            final notificationCubit = context.read<NotificationCubit>();
            final notification = state.notification;
            Navigator.pop(context);
            userBloc.add(GetUserByUidEvent(state.user.uid));

            final title = notification['title'];
            final body = notification['body'];
            final notificationId = notification['noti_id'];
            if (title is String &&
                body is String &&
                notificationId is int) {
              notificationCubit.showNotification(
                title,
                body,
                notificationId,
              );
            }
          } else if (state is UserUpdateFailure) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colorScheme.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.all(12),
              ),
            );
          } else if (state is UserLoading) {
            setState(() => _isLoading = true);
          }
        },
        child: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UserLoading && _isLoading) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: AppLoadingState(child: _EditProfileSkeleton()),
              );
            }

            // `UserError` truoc day roi vao nhanh nay nen man hinh xoay vo
            // han, khong thong bao va khong co nut thu lai.
            if (state is UserError) {
              return EmptyStateWidget(
                icon: Icons.cloud_off_rounded,
                title: 'Khong tai duoc ho so',
                message: state.message,
                isError: true,
                actionLabel: 'Thu lai',
                onAction: () {
                  final uid = context.read<AuthCubit>().state.userId;
                  if (uid != null && uid.isNotEmpty) {
                    context.read<UserBloc>().add(GetUserByUidEvent(uid));
                  }
                },
              );
            }

            if (state is! UserLoaded) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: AppLoadingState(child: _EditProfileSkeleton()),
              );
            }

            final user = state.user;
            // Khởi tạo các giá trị khi lần đầu build
            _name = _name.isEmpty ? user.name : _name;
            _phone = _phone.isEmpty ? user.phone : _phone;
            _bio = _bio.isEmpty ? user.bio : _bio;
            _gender ??=
                _genderOptions.contains(user.gender)
                    ? user.gender
                    // Không tự gán "Nam" cho hồ sơ chưa rõ giới tính.
                    : _genderOptions.last;
            _birthdate ??= user.birthdate;
            final avatarUrl =
                user.avatarUrl.startsWith('http')
                    ? user.avatarUrl
                    : ApiConfig.getImageUrl(user.avatarUrl);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Header section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(bottom: 30),
                    decoration: BoxDecoration(
                      color: isDark ? colorScheme.surface : colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.1),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Avatar section
                        GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        isDark
                                            ? colorScheme.onSurface.withValues(alpha: 0.2)
                                            : Colors.white.withValues(alpha: 0.8),
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 60,
                                  backgroundColor:
                                      isDark
                                          ? colorScheme.surfaceContainerHighest
                                          : Colors.white.withValues(alpha: 0.9),
                                  backgroundImage:
                                      _imageFile != null
                                          ? FileImage(_imageFile!)
                                          : (user.avatarUrl.isNotEmpty
                                                  ? NetworkImage(avatarUrl)
                                                  : null)
                                              as ImageProvider?,
                                  child:
                                      user.avatarUrl.isEmpty &&
                                              _imageFile == null
                                          ? Icon(
                                            Icons.person,
                                            size: 50,
                                            color:
                                                isDark
                                                    ? colorScheme.onSurface
                                                        .withValues(alpha: 0.4)
                                                    : colorScheme.primary
                                                        .withValues(alpha: 0.3),
                                          )
                                          : null,
                                ),
                              ),
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    isDark
                                        ? colorScheme.primaryContainer
                                        : Colors.white,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: colorScheme.primary,
                                  child: Icon(
                                    Icons.camera_alt,
                                    color:
                                        isDark
                                            ? colorScheme.onPrimary
                                            : Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Cập nhật thông tin cá nhân',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color:
                                isDark ? colorScheme.onSurface : Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thông tin cá nhân',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Họ và tên
                          _buildFormField(
                            label: 'Họ và tên',
                            initialValue: _name,
                            onChanged: (v) => setState(() => _name = v),
                            icon: Icons.person_outline,
                            theme: theme,
                          ),

                          const SizedBox(height: 16),

                          // Số điện thoại
                          _buildFormField(
                            label: 'Số điện thoại',
                            initialValue: _phone,
                            onChanged: (v) => setState(() => _phone = v),
                            icon: Icons.phone_outlined,
                            theme: theme,
                            keyboardType: TextInputType.phone,
                            validator: (v) {
                              final phone = v?.trim() ?? '';
                              if (phone.isEmpty) return null;

                              final phoneRegExp = RegExp(r'^\+?[0-9]{10,15}$');
                              if (!phoneRegExp.hasMatch(phone)) {
                                return 'Số điện thoại không hợp lệ';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // Giới tính và ngày sinh
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormDropdown(
                                  label: 'Giới tính',
                                  value: _gender,
                                  items: _genderOptions,
                                  onChanged: (v) => setState(() => _gender = v),
                                  icon: Icons.wc_outlined,
                                  theme: theme,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildFormDatePicker(
                                  label: 'Ngày sinh',
                                  value:
                                      _birthdate != null
                                          ? dateFmt.format(_birthdate!)
                                          : 'Chọn ngày sinh',
                                  onTap: _pickDate,
                                  icon: Icons.calendar_today_outlined,
                                  theme: theme,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          Text(
                            'Giới thiệu',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildFormField(
                            label: 'Tiểu sử',
                            initialValue: _bio,
                            onChanged: (v) => setState(() => _bio = v),
                            icon: Icons.description_outlined,
                            maxLines: 4,
                            theme: theme,
                            hintText: 'Mô tả ngắn về bản thân bạn...',
                            validator: (_) => null,
                          ),

                          const SizedBox(height: 32),

                          AppButton.label(
                            fullWidth: true,
                            size: AppSize.large,
                            isLoading: _isLoading,
                            label: 'Lưu thay đổi',
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                setState(() => _isLoading = true);
                                context.read<UserBloc>().add(
                                  UpdateUserProfileEvent(
                                    uid: user.uid,
                                    name: _name,
                                    phone: _phone,
                                    bio: _bio,
                                    gender: _gender!,
                                    birthdate: _birthdate,
                                    avatarFile: _imageFile,
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required String initialValue,
    required ValueChanged<String> onChanged,
    required IconData icon,
    required ThemeData theme,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    String? hintText,
  }) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:
                    isDark
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppTextField(
          initialValue: initialValue,
          maxLines: maxLines,
          onChanged: onChanged,
          validator:
              validator ??
              ((v) =>
                  v == null || v.trim().isEmpty ? 'Không được để trống' : null),
          keyboardType: keyboardType,
          style: TextStyle(
            color:
                isDark ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color:
                  isDark
                      ? colorScheme.onSurface.withValues(alpha: 0.5)
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            filled: true,
            fillColor:
                isDark
                    ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            errorStyle: TextStyle(color: colorScheme.error),
          ),
        ),
      ],
    );
  }

  Widget _buildFormDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required IconData icon,
    required ThemeData theme,
  }) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:
                    isDark
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items:
              items
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
          onChanged: onChanged,
          validator: (v) => v == null ? 'Vui lòng chọn giới tính' : null,
          style: TextStyle(
            color:
                isDark ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          ),
          dropdownColor:
              isDark
                  ? colorScheme.surfaceContainerHighest
                  : theme.scaffoldBackgroundColor,
          decoration: InputDecoration(
            filled: true,
            fillColor:
                isDark
                    ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            errorStyle: TextStyle(color: colorScheme.error),
          ),
          icon: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
          isExpanded: true,
        ),
      ],
    );
  }

  Widget _buildFormDatePicker({
    required String label,
    required String value,
    required VoidCallback onTap,
    required IconData icon,
    required ThemeData theme,
  }) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:
                    isDark
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color:
                  isDark
                      ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                      : colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color:
                        value == 'Chọn ngày sinh'
                            ? (isDark
                                ? colorScheme.onSurface.withValues(alpha: 0.5)
                                : colorScheme.onSurfaceVariant.withValues(alpha: 0.5))
                            : (isDark
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant),
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: colorScheme.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EditProfileSkeleton extends StatelessWidget {
  const _EditProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppSkeleton.avatar(size: 96),
        SizedBox(height: AppSpacing.lg),
        AppSkeleton.text(width: 160),
        SizedBox(height: AppSpacing.md),
        AppSkeleton.text(width: 120),
        SizedBox(height: AppSpacing.xxl),
        AppSkeleton.card(height: 56),
        SizedBox(height: AppSpacing.md),
        AppSkeleton.card(height: 56),
        SizedBox(height: AppSpacing.md),
        AppSkeleton.card(height: 56),
        SizedBox(height: AppSpacing.md),
        AppSkeleton.card(height: 100),
      ],
    );
  }
}
