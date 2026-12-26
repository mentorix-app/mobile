import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';

/// UUID установки: создаётся один раз и живёт до удаления приложения.
///
/// Это не секрет, но лежит в Keychain с доступом `this_device`, а не в
/// `shared_preferences`: те попадают в резервную копию, и новый iPhone,
/// восстановленный из неё, получил бы id старого — телефоны перебивали бы
/// регистрацию друг друга. После переустановки Keychain чистит
/// `TokenStorage.ensureFreshInstall`.
class InstallationIdStorage {
  InstallationIdStorage(this._storage);

  final FlutterSecureStorage _storage;
  String? _cached;

  /// Ошибка чтения Keychain пробрасывается: новый id при живом старом оставил бы
  /// на сервере лишнюю регистрацию.
  Future<String> read() async {
    final known = _cached ?? await _storage.read(key: StorageKeys.installationId);
    if (known != null) return _cached = known;

    final created = _uuidV4(Random.secure());
    await _storage.write(key: StorageKeys.installationId, value: created);
    return _cached = created;
  }

  static String _uuidV4(Random random) {
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
