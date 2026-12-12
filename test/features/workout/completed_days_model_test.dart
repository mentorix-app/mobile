import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/workout/data/models/trainer_program_model.dart';

void main() {
  test('completed_days: day_key, completed_at и completion_id', () {
    final program = TrainerProgramModel.fromJson({
      'completed_days': [
        {
          'day_key': 'k1',
          'completed_at': '2026-12-07T10:00:00Z',
          'completion_id': 'c1',
        },
        {'day_key': 'k2'},
        {'completion_id': 'no-key'},
      ],
    }, trainerId: 't');

    expect(program.completedDayKeys, {'k1', 'k2'});
    expect(program.completedAt['k1'], DateTime.utc(2026, 12, 7, 10));
    expect(program.completedAt.containsKey('k2'), isFalse);
    expect(program.completionIds, {'k1': 'c1'});
  });
}
