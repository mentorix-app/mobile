import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/features/shell/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:mentorix_app/features/shell/presentation/widgets/arena_refresh_on_resume.dart';

/// Оболочка клиента (S-07): вкладки [tabs] с нижней панелью. У каждой вкладки
/// свой стек страниц и сохранённая прокрутка (`StatefulShellRoute.indexedStack`).
///
/// Панель плавает над контентом (`extendBody: true`): `Scaffold` отдаёт её высоту
/// содержимому в `MediaQuery.padding.bottom`, и экран вкладки либо оставляет
/// `SafeArea` с нижним отступом, либо кончается `AppBottomBarInset`. Повторное
/// нажатие на текущую вкладку возвращает её на корневой экран.
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
    required this.tabs,
  });

  final StatefulNavigationShell navigationShell;
  final List<ShellTab> tabs;

  void _onTap(BuildContext context, int index) {
    if (tabs[index] == ShellTab.arena && index != navigationShell.currentIndex) {
      context.read<ArenaListCubit>().refresh(silent: true);
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Без вкладки «Арена» нет и её кубита.
    final hasArena = tabs.contains(ShellTab.arena);
    final arenaNews =
        hasArena && context.select((ArenaListCubit c) => c.state.hasNews);
    final shell = Scaffold(
      backgroundColor: context.themeExt.background,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        tabs: tabs,
        currentIndex: navigationShell.currentIndex,
        badges: {if (arenaNews) ShellTab.arena},
        onTap: (index) => _onTap(context, index),
      ),
    );
    return hasArena ? ArenaRefreshOnResume(child: shell) : shell;
  }
}
