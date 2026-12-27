import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Переход к экрану-детали поверх вкладок (программа, день, рейтинг).
///
/// Экран всегда кладётся сверху (`push`), поэтому одно «Назад» возвращает туда,
/// откуда он открыт. Исключение — кольцо «день ↔ рейтинг»: если нужный экран
/// лежит прямо под текущим, текущий закрывается, а не копится в стеке.
extension DetailNavigation on GoRouter {
  void openDetail(String location, {Object? extra}) {
    final paths = _openPaths();
    final below = paths.length > 1 ? paths[paths.length - 2] : null;
    if (below == Uri.parse(location).path && canPop()) {
      pop();
      return;
    }
    push(location, extra: extra);
  }

  /// Пути открытых страниц снизу вверх.
  List<String> _openPaths() {
    final paths = <String>[];
    void visit(List<RouteMatchBase> matches) {
      for (final match in matches) {
        switch (match) {
          case ShellRouteMatch(:final matches):
            visit(matches);
          case ImperativeRouteMatch(:final matches):
            paths.add(matches.uri.path);
          case RouteMatch():
            paths.add(Uri(path: match.matchedLocation).path);
        }
      }
    }

    visit(routerDelegate.currentConfiguration.matches);
    return paths;
  }
}

extension DetailNavigationContext on BuildContext {
  void openDetail(String location, {Object? extra}) =>
      GoRouter.of(this).openDetail(location, extra: extra);
}
