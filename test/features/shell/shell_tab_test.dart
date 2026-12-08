import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';

void main() {
  test('по умолчанию пять вкладок в порядке S-07', () {
    expect(ShellTab.enabled(const FeatureFlags()), [
      ShellTab.today,
      ShellTab.trainers,
      ShellTab.arena,
      ShellTab.progress,
      ShellTab.profile,
    ]);
    expect(
      [for (final tab in ShellTab.values) tab.rootPath],
      ['/', '/trainers', '/arena', '/progress', '/profile'],
    );
  });

  test('флаги скрывают «Сегодня» и «Арену» целиком', () {
    expect(
      ShellTab.enabled(const FeatureFlags(today: false, arena: false)),
      [ShellTab.trainers, ShellTab.progress, ShellTab.profile],
    );
  });

  test('Тренировки и Арена — экраны после онбординга', () {
    expect(RouteNames.isWorkoutLocation(RouteNames.trainers), isTrue);
    expect(RouteNames.isWorkoutLocation(RouteNames.arena), isTrue);
    expect(RouteNames.isWorkoutLocation('/arena/x'), isTrue);
    expect(RouteNames.isWorkoutLocation(RouteNames.profile), isFalse);
  });
}
