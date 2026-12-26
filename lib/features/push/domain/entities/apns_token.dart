import 'package:equatable/equatable.dart';

/// Сервер APNs, которому известен токен. [wire] — значение в API.
enum ApnsEnvironment {
  /// Сборка из Xcode.
  sandbox('sandbox'),

  /// TestFlight и App Store.
  production('production');

  const ApnsEnvironment(this.wire);

  final String wire;

  static ApnsEnvironment? fromWire(Object? value) {
    for (final environment in values) {
      if (environment.wire == value) return environment;
    }
    return null;
  }
}

/// Токен устройства (hex) и среда, в которой он выдан.
class ApnsToken extends Equatable {
  const ApnsToken({required this.value, required this.environment});

  final String value;
  final ApnsEnvironment environment;

  @override
  List<Object?> get props => [value, environment];

  /// Токен — секрет: в лог не попадает.
  @override
  String toString() => 'ApnsToken(${environment.wire})';
}
