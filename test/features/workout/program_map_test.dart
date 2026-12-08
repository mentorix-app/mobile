import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/workout/presentation/program_map.dart';

import '../../helpers/workout_builders.dart';

void main() {
  List<int> visible(ProgramMap map) => [
    for (final r in map.visibleRows(expanded: false)) r.weekNumber,
  ];

  test('клетки: сделано, далее, впереди, отдых, пусто', () {
    final map = ProgramMap.of(trainerProgram(
      [
        week(1, [trainingDay(1, key: 'a'), noteDay(2), trainingDay(3, key: 'c'), trainingDay(4, key: 'd')]),
        week(2, [trainingDay(1, key: 'e')]),
      ],
      completed: {'a'},
    ));

    expect(map.columns, 4);
    expect(map.currentWeek, 1);
    expect([for (final c in map.rows.first.cells) c.kind], [
      ProgramMapCellKind.done,
      ProgramMapCellKind.rest,
      ProgramMapCellKind.next,
      ProgramMapCellKind.todo,
    ]);
    expect(map.rows.first.cells[1].hasNote, isTrue);
    expect(map.rows.first.cells[1].canOpen, isTrue, reason: 'отдых с заметкой открывается');
    expect(map.rows.last.cells.skip(1).every((c) => c.kind == ProgramMapCellKind.empty), isTrue);
  });

  test('отдых без заметки не открывается', () {
    final map = ProgramMap.of(trainerProgram([week(1, [restDay(1), trainingDay(2)])]));
    expect(map.rows.single.cells.first.canOpen, isFalse);
  });

  test('длинная программа: текущая ± 2, у краёв окно сдвигается', () {
    ProgramMap mapWithDone(int done) => ProgramMap.of(trainerProgram(
      [for (var n = 1; n <= 8; n++) week(n, [trainingDay(1, key: 'k$n')])],
      completed: {for (var n = 1; n <= done; n++) 'k$n'},
    ));

    expect(visible(mapWithDone(0)), [1, 2, 3, 4, 5]);
    expect(visible(mapWithDone(4)), [3, 4, 5, 6, 7]);
    expect(visible(mapWithDone(8)), [4, 5, 6, 7, 8], reason: 'всё выполнено — последняя');
    expect(mapWithDone(0).hiddenCount, 3);
    expect(mapWithDone(0).visibleRows(expanded: true), hasLength(8));
  });

  test('пять недель и меньше — без «ещё»', () {
    final map = ProgramMap.of(trainerProgram([for (var n = 1; n <= 5; n++) week(n, [trainingDay(1, key: 'k$n')])]));
    expect(map.isLong, isFalse);
    expect(map.hiddenCount, 0);
  });
}
