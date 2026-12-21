import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mentorix_app/core/config/api_config.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/logging/secret_masker.dart';
import 'package:mentorix_app/core/network/api_error_codes.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mentorix_app/features/auth/data/models/linked_trainer_model.dart';
import 'package:mentorix_app/features/auth/data/models/user_profile_model.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/profile/data/avatar_jpeg_encoder.dart';
import 'package:mentorix_app/features/profile/domain/entities/avatar_source.dart';
import 'package:mentorix_app/features/profile/domain/repositories/avatar_photo_picker.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/fake_http_adapter.dart';

class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.answer);
  final ResponseBody answer;
  late RequestOptions request;
  final List<int> bytes = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    return answer;
  }

  @override
  void close({bool force = false}) {}
}

class FakePicker implements AvatarPhotoPicker {
  Uint8List? result;
  AuthFailure? failure;
  @override
  Future<Uint8List?> pick(
    AvatarSource source, {
    required String cropTitle,
  }) async {
    if (failure case final error?) throw error;
    return result;
  }
}

void main() {
  test('GET /auth/me: full signed URL, empty or malformed → initials', () {
    final profile = UserProfileModel.fromJson({
      'user_id': 'u',
      'avatar_url': '/users/u/avatar?exp=1&sig=s&v=2',
    });
    expect(
      profile.avatarUrl,
      '${ApiConfig.baseUrl}/users/u/avatar?exp=1&sig=s&v=2',
    );
    for (final value in [null, '', 42]) {
      expect(
        UserProfileModel.fromJson({
          'user_id': 'u',
          'avatar_url': value,
        }).avatarUrl,
        '',
      );
    }
    expect(
      profile.withAvatar('${ApiConfig.baseUrl}/users/u/avatar?v=3'),
      isNot(profile),
    );
  });

  test(
    'trainer avatar version changes equality and preserves complete query',
    () {
      LinkedTrainerModel trainer(String version) =>
          LinkedTrainerModel.fromJson({
            'trainer_id': 't',
            'avatar_url': '/users/t/avatar?exp=1&sig=s&v=$version',
          });
      expect(trainer('1'), isNot(trainer('2')));
      expect(
        trainer('2').avatarUrl,
        '${ApiConfig.baseUrl}/users/t/avatar?exp=1&sig=s&v=2',
      );
    },
  );

  test('PUT sends JPEG as raw bytes on the wire; DELETE accepts 204', () async {
    final jpeg = Uint8List.fromList([255, 216, 1, 2, 255, 217]);
    final adapter = RecordingAdapter(
      jsonBody({'avatar_url': '/users/u/avatar?v=2'}),
    );
    final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl))
      ..httpClientAdapter = adapter;
    final remote = AuthRemoteDataSource(apiDio: dio);
    expect(
      await remote.uploadAvatar(jpeg),
      '${ApiConfig.baseUrl}/users/u/avatar?v=2',
    );
    expect(adapter.request.path, ApiEndpoints.clientAvatar);
    expect(adapter.request.method, 'PUT');
    expect(adapter.request.contentType, 'image/jpeg');
    expect(adapter.bytes, jpeg);
    final deletion = RecordingAdapter(ResponseBody.fromString('', 204));
    dio.httpClientAdapter = deletion;
    await remote.deleteAvatar();
    expect(deletion.request.method, 'DELETE');
    expect(deletion.request.path, ApiEndpoints.clientAvatar);
    expect(deletion.bytes, isEmpty);
  });

  for (final (code, failure) in [
    (ApiErrorCodes.payloadTooLarge, AvatarTooLargeFailure),
    (ApiErrorCodes.unsupportedMediaType, AvatarUnsupportedFailure),
    (ApiErrorCodes.badRequest, AvatarInvalidFailure),
  ]) {
    test(
      'avatar error $code is determined by code, not status or message',
      () async {
        final adapter = RecordingAdapter(
          jsonBody({'code': code, 'message': 'unrelated'}, status: 418),
        );
        final remote = AuthRemoteDataSource(
          apiDio: Dio(BaseOptions(baseUrl: ApiConfig.baseUrl))
            ..httpClientAdapter = adapter,
        );
        await expectLater(
          remote.uploadAvatar(Uint8List(1)),
          throwsA(predicate((Object e) => e.runtimeType == failure)),
        );
      },
    );
  }

  test('JPEG resizes, bakes EXIF orientation and drops metadata', () {
    final source = img.Image(width: 1200, height: 1200);
    img.fillRect(
      source,
      x1: 0,
      y1: 0,
      x2: 599,
      y2: 1199,
      color: img.ColorRgb8(250, 0, 0),
    );
    img.fillRect(
      source,
      x1: 600,
      y1: 0,
      x2: 1199,
      y2: 1199,
      color: img.ColorRgb8(0, 0, 250),
    );
    source.exif.imageIfd.orientation = 3;
    final result = encodeAvatarJpeg(img.encodeJpg(source))!;
    final decoded = img.decodeJpg(result)!;
    expect(decoded.width, 1024);
    expect(decoded.height, 1024);
    expect(decoded.getPixel(100, 100).b, greaterThan(200));
    expect(decoded.getPixel(900, 100).r, greaterThan(200));
    expect(decoded.exif.imageIfd.hasOrientation, isFalse);
    expect(result.length, lessThan(AvatarJpegEncoder.maxBytes));
  });

  test('signed links and raw bytes are never exposed in diagnostic bodies', () {
    expect(
      SecretMasker.maskBody(Uint8List.fromList([1, 2, 3])),
      SecretMasker.mask,
    );
    expect(
      SecretMasker.maskBody({'avatar_url': '/users/u/avatar?sig=secret'}),
      {'avatar_url': SecretMasker.mask},
    );
  });

  test(
    'avatar cubit: cancel, upload, error retains previous photo, delete',
    () async {
      final repository = FakeAuthRepository()..trainers = [testTrainer];
      final notifier = SessionExpiredNotifier();
      final session = SessionCubit(repository, notifier);
      final picker = FakePicker();
      final cubit = AvatarCubit(picker, session);
      addTearDown(() async {
        await cubit.close();
        await session.close();
        await notifier.dispose();
      });
      await session.authenticate();
      await cubit.choose(AvatarSource.gallery, cropTitle: 'Crop');
      expect(cubit.state, isA<AvatarIdle>());
      expect((session.state as SessionAuthenticated).profile.avatarUrl, '');
      picker.result = Uint8List(1);
      await cubit.choose(AvatarSource.camera, cropTitle: 'Crop');
      expect(
        (session.state as SessionAuthenticated).profile.avatarUrl,
        repository.uploadedAvatarUrl,
      );
      expect((session.state as SessionAuthenticated).trainers, [testTrainer]);
      repository.avatarFailure = const AvatarInvalidFailure();
      await cubit.choose(AvatarSource.gallery, cropTitle: 'Crop');
      expect(cubit.state, isA<AvatarFailed>());
      expect(
        (session.state as SessionAuthenticated).profile.avatarUrl,
        repository.uploadedAvatarUrl,
      );
      repository.avatarFailure = null;
      await cubit.remove();
      expect((session.state as SessionAuthenticated).profile.avatarUrl, '');
    },
  );
}
