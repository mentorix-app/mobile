import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';

void main() {
  test('изменение в любом источнике: сначала кэш, потом экраны', () async {
    final workouts = StreamController<void>.broadcast();
    final arena = StreamController<void>.broadcast();
    final log = <String>[];
    final cubit = ClientActivityCubit(
      sources: [workouts.stream, arena.stream],
      dropCaches: () => log.add('cache'),
    );
    final subscription = cubit.stream.listen((n) => log.add('screens $n'));

    workouts.add(null);
    await pumpEventQueue();
    arena.add(null);
    await pumpEventQueue();
    cubit.touch();
    await pumpEventQueue();

    expect(log, ['cache', 'screens 1', 'cache', 'screens 2', 'cache', 'screens 3']);
    await subscription.cancel();
    await cubit.close();
    expect(workouts.hasListener, isFalse);
    expect(arena.hasListener, isFalse);
  });
}
