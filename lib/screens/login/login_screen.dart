import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/config/app_router.dart';
import 'package:lms/apps/config/app_theme.dart';
import 'package:lms/apps/ui/app_ui.dart';
import 'package:lms/blocs/theme/theme_bloc.dart';
import 'package:lms/blocs/theme/theme_state.dart';
import 'package:lms/screens/signup/signup_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor =
        isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return AppScreen(
          backgroundColor: backgroundColor,
          body: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xxl,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Hình minh hoạ lớn phía trên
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
                          isDark
                              ? 'assets/images/login_dark.png'
                              : 'assets/images/login_light.png',
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Icon(
                                Icons.person,
                                size: 90,
                                color: AppTheme.primary,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppText(
                      "Chào mừng bạn đến!",
                      variant: AppTextVariant.headlineSmall,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppText(
                      "Hãy bắt đầu hành trình học hỏi cùng LMS",
                      variant: AppTextVariant.bodyMedium,
                      style: TextStyle(color: textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    AppButton.label(
                      fullWidth: true,
                      size: AppSize.large,
                      label: 'Đăng nhập',
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRouter.loginWithPassword,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    // Don't have an account section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          "Chưa có tài khoản? ",
                          variant: AppTextVariant.bodyMedium,
                          style: TextStyle(color: textSecondary),
                        ),
                        AppButton(
                          variant: AppButtonVariant.text,
                          size: AppSize.small,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SignUpScreen(),
                              ),
                            );
                          },
                          child: AppText(
                            "Đăng ký",
                            variant: AppTextVariant.labelLarge,
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
