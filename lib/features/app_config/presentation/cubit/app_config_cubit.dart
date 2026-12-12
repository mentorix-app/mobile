import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';
import 'package:mentorix_app/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_state.dart';
import 'package:mentorix_app/features/app_update/domain/app_version.dart';

/// Конфигурация приложения (F8): грузится при старте и при возврате в
/// приложение, но не чаще раза в [minInterval]. Один экземпляр на приложение
/// (`registerLazySingleton`): на него смотрят и гейт обновления, и фичи.
/// Ошибка сети состояния не меняет — остаются последние значения.
class AppConfigCubit extends Cubit<AppConfigState> {
  AppConfigCubit({
    required AppConfigRepository repository,
    required this.currentVersion,
    required this.isIos,
    DateTime Function() now = DateTime.now,
  }) : _repository = repository,
       _now = now,
       super(
         _stateOf(repository.cached(), currentVersion: currentVersion, isIos: isIos),
       );

  static const minInterval = Duration(minutes: 5);

  final AppConfigRepository _repository;
  final DateTime Function() _now;
  final String currentVersion;
  final bool isIos;

  DateTime? _lastFetchAt;
  bool _loading = false;

  /// Запрос при старте.
  Future<void> load() => _fetch(force: true);

  /// Возврат в приложение: не чаще раза в [minInterval].
  Future<void> onResumed() => _fetch(force: false);

  Future<void> _fetch({required bool force}) async {
    if (_loading) return;
    final last = _lastFetchAt;
    if (!force && last != null && _now().difference(last) < minInterval) return;

    _loading = true;
    _lastFetchAt = _now();
    try {
      final config = await _repository.fetch();
      if (isClosed) return;
      emit(_stateOf(config, currentVersion: currentVersion, isIos: isIos));
    } finally {
      _loading = false;
    }
  }

  static AppConfigState _stateOf(
    AppConfig config, {
    required String currentVersion,
    required bool isIos,
  }) => AppConfigState(
    config: config,
    updateRequired: isUpdateRequired(
      current: currentVersion,
      minimum: isIos ? config.minVersionIos : config.minVersionAndroid,
    ),
  );
}
