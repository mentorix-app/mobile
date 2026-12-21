import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/api_config.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/network/api_error_codes.dart';
import 'package:mentorix_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mentorix_app/features/auth/data/models/linked_trainer_model.dart';
import 'package:mentorix_app/features/auth/data/models/trainer_sharing_model.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/fake_http_adapter.dart';

void main() {
  test(
    'shares_health is true only for a JSON boolean true, defaults false',
    () {
      for (final value in [null, false, 'true', 1, true]) {
        final item = LinkedTrainerModel.fromJson({
          'trainer_id': 't',
          'shares_health': value,
        });
        expect(item.sharesHealth, value == true);
      }
      expect(
        LinkedTrainerModel.fromJson({'trainer_id': 't'}).sharesHealth,
        isFalse,
      );
      expect(
        () => TrainerSharingModel.fromJson({
          'trainer_id': 'wrong',
          'shares_health': true,
        }, trainerId: 't'),
        throwsFormatException,
      );
      expect(
        () => TrainerSharingModel.fromJson({
          'trainer_id': 't',
          'shares_health': 'true',
        }, trainerId: 't'),
        throwsFormatException,
      );
    },
  );

  test('PATCH body and server-confirmed value', () async {
    final adapter = FakeHttpAdapter(
      (_) async => jsonBody({'trainer_id': 't', 'shares_health': false}),
    );
    final remote = AuthRemoteDataSource(
      apiDio: Dio(BaseOptions(baseUrl: ApiConfig.baseUrl))
        ..httpClientAdapter = adapter,
    );
    expect(await remote.updateTrainerSharing('t', true), isFalse);
    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.path, ApiEndpoints.clientTrainerSharing('t'));
    expect(request.data, {'shares_health': true});
  });

  for (final (code, failure) in [
    (ApiErrorCodes.clientNotLinked, SharingNotLinkedFailure),
    (ApiErrorCodes.clientBlocked, SharingBlockedFailure),
  ]) {
    test(
      'sharing error $code uses code independently of message/status',
      () async {
        final adapter = FakeHttpAdapter(
          (_) async =>
              jsonBody({'code': code, 'message': 'unrelated'}, status: 418),
        );
        final remote = AuthRemoteDataSource(
          apiDio: Dio(BaseOptions(baseUrl: ApiConfig.baseUrl))
            ..httpClientAdapter = adapter,
        );
        await expectLater(
          remote.updateTrainerSharing('t', true),
          throwsA(predicate((Object e) => e.runtimeType == failure)),
        );
      },
    );
  }

  test(
    'optimistic change, duplicate tap ignored, rollback affects only failed row',
    () async {
      final repository = FakeAuthRepository()
        ..trainers = [
          testTrainer,
          const LinkedTrainer(trainerId: 'other', trainerDisplayName: 'Other'),
        ];
      final cubit = HealthSharingCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final first = Completer<bool>();
      repository.sharingGate = first;
      final pending = cubit.toggle(testTrainer.trainerId, true);
      expect(
        (cubit.state as HealthSharingLoaded).trainers.first.sharesHealth,
        isTrue,
      );
      expect((cubit.state as HealthSharingLoaded).pending, {
        testTrainer.trainerId,
      });
      await cubit.toggle(testTrainer.trainerId, false); // duplicate ignored
      repository.sharingGate = null;
      await cubit.toggle('other', true);
      first.completeError(const SharingBlockedFailure());
      await pending;
      final loaded = cubit.state as HealthSharingLoaded;
      expect(loaded.trainers.first.sharesHealth, isFalse);
      expect(loaded.trainers.last.sharesHealth, isTrue);
      expect(loaded.pending, isEmpty);
      expect(loaded.failure, isA<SharingBlockedFailure>());
    },
  );

  test('server-confirmed value wins over optimistic value', () async {
    final repository = FakeAuthRepository()..trainers = [testTrainer];
    final cubit = HealthSharingCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    repository.sharingGate = Completer<bool>()..complete(false);
    await cubit.toggle(testTrainer.trainerId, true);
    expect(
      (cubit.state as HealthSharingLoaded).trainers.single.sharesHealth,
      isFalse,
    );
  });
}
