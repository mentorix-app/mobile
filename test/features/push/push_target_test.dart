import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/push/domain/entities/push_target.dart';

void main() {
  const id = '0b8f7a52-3c1d-4e6f-9a70-1b2c3d4e5f60';

  test('разрешённые маршруты', () {
    expect(PushTarget.parse('/trainers/$id'), const PushProgramTarget(id));
    expect(PushTarget.parse('/completions/$id'), const PushCompletionTarget(id));
    expect(PushTarget.parse('/arena/$id'), const PushArenaTarget(id));
  });

  test('всё остальное не открывается', () {
    for (final route in [
      '',
      '/',
      '/trainers',
      '/trainers/',
      '/trainers/aziz',
      '/trainers/$id/',
      '/trainers/$id/days/d1',
      '/trainers/$id?tab=1',
      '/trainers/$id#x',
      '/trainers/$id\n',
      'trainers/$id',
      '//trainers/$id',
      '/arena',
      '/arena/$id/reveal',
      '/profile/$id',
      '/profile/settings',
      'https://evil.example/trainers/$id',
      'mentorix://trainers/$id',
    ]) {
      expect(PushTarget.parse(route), isNull, reason: route);
    }
  });
}
