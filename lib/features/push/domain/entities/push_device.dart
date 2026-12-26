import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/push/domain/entities/apns_token.dart';

/// То, что сервер знает о телефоне. Изменилось — телефон регистрируется заново.
class PushDevice extends Equatable {
  const PushDevice({
    required this.token,
    required this.appVersion,
    required this.languageCode,
  });

  final ApnsToken token;
  final String appVersion;

  /// Язык приложения: на нём сервер пишет текст push.
  final String languageCode;

  @override
  List<Object?> get props => [token, appVersion, languageCode];
}
