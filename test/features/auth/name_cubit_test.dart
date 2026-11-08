import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/auth/domain/entities/user_profile.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late SessionExpiredNotifier notifier;
  late SessionCubit session;
  late NameCubit cubit;

  setUp(() async {
    repository = FakeAuthRepository()
      ..hasSession = true
      ..trainers = const [testTrainer];
    notifier = SessionExpiredNotifier();
    session = SessionCubit(repository, notifier);
    await session.authenticate();
    cubit = NameCubit(session);
  });

  tearDown(() async {
    await cubit.close();
    await session.close();
    await notifier.dispose();
  });

  group('NameCubit', () {
    test('имя обрезается и уходит в PATCH; профиль в сессии обновлён, тренеры прежние', () async {
      await cubit.save('  Анна Иванова  ');

      expect(repository.updatedNames, ['Анна Иванова']);
      expect(cubit.state, const NameSaved());
      final state = session.state as SessionAuthenticated;
      expect(state.profile.name, 'Анна Иванова');
      expect(state.trainers, const [testTrainer]);
    });

    test('пустое имя и пробелы не отправляются', () async {
      await cubit.save('');
      await cubit.save('   ');

      expect(repository.updatedNames, isEmpty);
      expect(cubit.state, const NameInitial());
    });

    test('ошибка → NameFailed, профиль не менялся', () async {
      repository.updateNameFailure = const NetworkFailure();

      await cubit.save('Анна');

      expect(cubit.state, const NameFailed(NetworkFailure()));
      expect((session.state as SessionAuthenticated).profile.name, testProfile.name);
    });

    test('повтор после ошибки проходит', () async {
      repository.updateNameFailure = const NetworkFailure();
      await cubit.save('Анна');

      repository.updateNameFailure = null;
      await cubit.save('Анна');

      expect(cubit.state, const NameSaved());
    });

    test('предел длины — 100 символов, как в контракте', () {
      expect(NameCubit.maxLength, 100);
    });
  });

  group('порядок экранов: имя первым', () {
    late OnboardingFlow flow;

    UserProfile profile({String name = '', List<String> roles = const [], bool tg = false}) =>
        UserProfile(
          userId: 'u',
          email: 'e@x.y',
          name: name,
          telegramLinked: tg,
          roles: roles,
        );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      flow = OnboardingFlow(await SharedPreferences.getInstance());
    });

    test('пустое имя — «Как вас зовут?» у всех ролей', () {
      for (final roles in [<String>[], ['client'], ['trainer'], ['admin']]) {
        expect(
          flow.nextRoute(profile(roles: roles), hasTrainer: true),
          RouteNames.onboardingName,
          reason: '$roles',
        );
      }
    });

    test('пробелы вместо имени — тоже пустое', () {
      expect(flow.nextRoute(profile(name: '   '), hasTrainer: true), RouteNames.onboardingName);
    });

    test('имя есть: дальше Telegram, а тренеру и администратору — их экран', () {
      expect(flow.nextRoute(profile(name: 'А'), hasTrainer: true), RouteNames.telegramOffer);
      expect(
        flow.nextRoute(profile(name: 'А', roles: ['trainer']), hasTrainer: false),
        RouteNames.trainerWebOnly,
      );
      expect(
        flow.nextRoute(profile(name: 'А', roles: ['admin']), hasTrainer: false),
        RouteNames.adminWebOnly,
      );
    });
  });
}
