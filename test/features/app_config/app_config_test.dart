import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/features/app_config/data/models/app_config_model.dart';
import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';
import 'package:mentorix_app/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';

class _Repo implements AppConfigRepository {
  _Repo(this.next);
  AppConfig next;
  int fetches = 0;

  @override
  AppConfig cached() => AppConfig.defaults;

  @override
  Future<AppConfig> fetch() async {
    fetches++;
    return next;
  }
}

void main() {
  test('разбор: полный ответ', () {
    final c = AppConfigModel.fromJson({
      'min_supported_version': {'ios': '1.4.0', 'android': '1.3.2'},
      'flags': {
        'arena_enabled': false,
        'health_enabled': true,
        'timers_enabled': false,
        'stickers_enabled': true,
      },
    });
    expect(c.minVersionIos, '1.4.0');
    expect(c.minVersionAndroid, '1.3.2');
    expect(c.arenaEnabled, isFalse);
    expect(c.timersEnabled, isFalse);
    expect(c.stickersEnabled, isTrue);
  });

  test('разбор: пустой ответ даёт значения по умолчанию', () {
    expect(AppConfigModel.fromJson({}), AppConfig.defaults);
  });

  test('кэш: кодирование и разбор туда-обратно, битая строка — null', () {
    const c = AppConfig(minVersionIos: '2.0.0', timersEnabled: false);
    expect(AppConfigModel.decode(AppConfigModel.encode(c)), c);
    expect(AppConfigModel.decode('{oops'), isNull);
    expect(AppConfigModel.decode(null), isNull);
  });

  test('флаги: локальный выключатель сильнее конфига', () {
    const base = FeatureFlags(arena: false);
    final f = base.withConfig(const AppConfig(timersEnabled: false));
    expect(f.arena, isFalse);
    expect(f.timers, isFalse);
    expect(f.stickers, isTrue);
  });

  group('AppConfigCubit', () {
    test('версия ниже минимальной своей платформы — нужно обновление', () async {
      final repo = _Repo(
        const AppConfig(minVersionIos: '1.4.0', minVersionAndroid: '1.0.0'),
      );
      final ios = AppConfigCubit(repository: repo, currentVersion: '1.3.9', isIos: true);
      final android = AppConfigCubit(
        repository: repo,
        currentVersion: '1.3.9',
        isIos: false,
      );
      await ios.load();
      await android.load();
      expect(ios.state.updateRequired, isTrue);
      expect(android.state.updateRequired, isFalse);
    });

    test('возврат в приложение — не чаще раза в 5 минут', () async {
      var now = DateTime(2026, 1, 1, 10);
      final repo = _Repo(AppConfig.defaults);
      final cubit = AppConfigCubit(
        repository: repo,
        currentVersion: '1.0.0',
        isIos: true,
        now: () => now,
      );
      await cubit.load();
      await cubit.onResumed();
      expect(repo.fetches, 1);
      now = now.add(const Duration(minutes: 5));
      await cubit.onResumed();
      expect(repo.fetches, 2);
    });
  });
}
