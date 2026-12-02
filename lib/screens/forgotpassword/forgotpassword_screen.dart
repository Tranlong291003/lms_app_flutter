import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/services/auth_service.dart';

class ForgotpasswordScreen extends StatefulWidget {
  const ForgotpasswordScreen({super.key});

  @override
  State<ForgotpasswordScreen> createState() => _ForgotpasswordScreenState();
}

class _ForgotpasswordScreenState extends State<ForgotpasswordScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  late AnimationController _dialogController;
  late Animation<double> _dialogScale;

  @override
  void initState() {
    super.initState();
    _dialogController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _dialogScale = CurvedAnimation(
      parent: _dialogController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _dialogController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _resetPassword() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      // `POST /api/auth/forgot-password` — API luôn trả cùng một thông điệp dù
      // email có tồn tại hay không (chống dò email đã đăng ký).
      await AuthService().forgotPassword(
        _emailController.text.trim(),
      );
      setState(() {
        _isLoading = false;
      });
      _dialogController.forward(from: 0);
      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: '',
        pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
        transitionBuilder: (context, anim1, anim2, child) {
          return ScaleTransition(
            scale: _dialogScale,
            child: AppAlertDialog(
              title: const AppText(
                'Thành công',
                variant: AppTextVariant.titleLarge,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: const AppText(
                'Hướng dẫn khôi phục mật khẩu đã được gửi đến email của bạn. Vui lòng kiểm tra hộp thư.',
              ),
              actions: [
                AppButton.label(
                  variant: AppButtonVariant.text,
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  label: 'Đã hiểu',
                ),
              ],
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor =
        isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight;
    final surfaceColor = isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    return AppScreen(
      backgroundColor: backgroundColor,
      appBar: AppAppBar(backgroundColor: backgroundColor),
      body: Center(
        child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.10),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/forgot_password.png',
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => Icon(
                              Icons.lock_reset_rounded,
                              size: 90,
                              color: AppTheme.primary,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Quên mật khẩu?',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Nhập email đã đăng ký để nhận hướng dẫn khôi phục mật khẩu.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Card(
                    color: surfaceColor,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Column(
                        children: [
                          AppTextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.email_rounded,
                                color: AppTheme.primary,
                              ),
                              labelText: 'Email',
                              labelStyle: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              hintText: 'Nhập email của bạn...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: AppTheme.primary.withValues(alpha: 0.2),
                                  width: 2,
                                ),
                              ),
                              errorText: _errorMessage,
                            ),
                            style: TextStyle(fontSize: 16, color: textPrimary),
                          ),
                          const SizedBox(height: 28),
                          AppButton.label(
                            fullWidth: true,
                            onPressed: _resetPassword,
                            isLoading: _isLoading,
                            label: 'Gửi yêu cầu',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    variant: AppButtonVariant.text,
                    onPressed: () => Navigator.pop(context),
                    child: AppText(
                      'Quay lại đăng nhập',
                      variant: AppTextVariant.labelLarge,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }
}
