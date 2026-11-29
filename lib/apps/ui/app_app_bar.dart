import 'package:flutter/material.dart';
import 'package:lms/apps/config/app_dimens.dart';
import 'package:lms/apps/utils/customAppBar.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.bottom,
    this.centerTitle,
    this.automaticallyImplyLeading = true,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool? centerTitle;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => Size.fromHeight(
    AppSizes.appBarHeight + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: AppSizes.appBarHeight,
    title: title,
    leading: leading,
    actions: actions,
    bottom: bottom,
    centerTitle: centerTitle ?? false,
    automaticallyImplyLeading: automaticallyImplyLeading,
  );
}

/// Thanh tiêu đề có tìm kiếm và menu, dùng lại hành vi hiện có của ứng dụng.
class AppSearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppSearchAppBar({
    super.key,
    this.title,
    this.showBack = false,
    this.onBack,
    this.showSearch = false,
    this.onSearchChanged,
    this.showMenu = false,
    this.menuItems,
    this.onMenuSelected,
    this.tabs,
    this.actions,
    this.centerTitle = false,
    this.showElevation = false,
    this.showBottomBorder = true,
  });

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showSearch;
  final ValueChanged<String>? onSearchChanged;
  final bool showMenu;
  final List<PopupMenuEntry<String>>? menuItems;
  final ValueChanged<String>? onMenuSelected;
  final List<Tab>? tabs;
  final List<Widget>? actions;
  final bool centerTitle;
  final bool showElevation;
  final bool showBottomBorder;

  @override
  Size get preferredSize => Size.fromHeight(
    AppSizes.appBarHeight +
        ((tabs?.isNotEmpty ?? false)
            ? kTextTabBarHeight
            : (showBottomBorder ? 1 : 0)),
  );

  @override
  Widget build(BuildContext context) => CustomAppBar(
    title: title,
    showBack: showBack,
    onBack: onBack,
    showSearch: showSearch,
    onSearchChanged: onSearchChanged,
    showMenu: showMenu,
    menuItems: menuItems,
    onMenuSelected: onMenuSelected,
    tabs: tabs,
    actions: actions,
    centerTitle: centerTitle,
    showElevation: showElevation,
    showBottomBorder: showBottomBorder,
  );
}
