import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/ui/app_tokens.dart';

/// Khung màn hình chung; nội dung tự quyết định cách cuộn.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.drawer,
    this.padding,
    this.safeArea = true,
    this.resizeToAvoidBottomInset,
    this.backgroundColor,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final EdgeInsetsGeometry? padding;
  final bool safeArea;
  final bool? resizeToAvoidBottomInset;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget content =
        padding == null ? body : Padding(padding: padding!, child: body);
    if (safeArea) content = SafeArea(child: content);
    return Scaffold(
      appBar: appBar,
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      backgroundColor: backgroundColor,
    );
  }
}

class AppScreenPadding extends StatelessWidget {
  const AppScreenPadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child);
}

/// Nội dung trang cuộn được và giới hạn chiều rộng trên màn hình lớn.
class AppScreenContent extends StatelessWidget {
  const AppScreenContent({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.maxWidth = AppTokens.screenContentMaxWidth,
    this.scrollable = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
    return scrollable ? SingleChildScrollView(child: content) : content;
  }
}
