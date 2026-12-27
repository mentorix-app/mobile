import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// «Данные клиента могли измениться»: день отмечен, результат Арены внесён или
/// удалён, приложение вернулось на экран (день отметили в боте, тренер ответил).
///
/// Состояние — счётчик, сам по себе он ничего не значит. Экраны слушают его через
/// `BlocListener` и **тихо** перечитывают своё: без скелетонов и без уведомления
/// об ошибке. Иначе вкладка под открытым экраном осталась бы со старыми данными:
/// её кубиты живут всё время (подход — `WorkoutsChangedSignal` Addicted Gym).
///
/// Один на все экраны клиента (`ClientScope`).
class ClientActivityCubit extends Cubit<int> {
  /// [sources] — потоки изменений репозиториев; [dropCaches] забывает
  /// сохранённые ответы **до** того, как экраны пойдут за новыми.
  ClientActivityCubit({
    required List<Stream<void>> sources,
    required void Function() dropCaches,
  }) : _dropCaches = dropCaches,
       super(0) {
    _subscriptions = [for (final source in sources) source.listen((_) => touch())];
  }

  final void Function() _dropCaches;
  late final List<StreamSubscription<void>> _subscriptions;

  void touch() {
    if (isClosed) return;
    _dropCaches();
    emit(state + 1);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
