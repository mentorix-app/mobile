import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/push/data/datasources/push_devices_remote_data_source.dart';
import 'package:mentorix_app/features/push/data/installation_id_storage.dart';
import 'package:mentorix_app/features/push/data/models/push_device_request.dart';
import 'package:mentorix_app/features/push/domain/entities/push_device.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_devices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushDevicesRepositoryImpl implements PushDevicesRepository {
  PushDevicesRepositoryImpl({
    required PushDevicesRemoteDataSource remote,
    required InstallationIdStorage installationId,
    required SharedPreferences prefs,
  }) : _remote = remote,
       _installationId = installationId,
       _prefs = prefs;

  final PushDevicesRemoteDataSource _remote;
  final InstallationIdStorage _installationId;
  final SharedPreferences _prefs;

  @override
  bool get mayBeRegistered =>
      _prefs.getBool(StorageKeys.pushDeviceRegistered) ?? false;

  @override
  Future<void> register(PushDevice device) async {
    final id = await _installationId.read();
    // До запроса: ответ может потеряться, а регистрация на сервере остаться.
    await _prefs.setBool(StorageKeys.pushDeviceRegistered, true);
    await _remote.put(id, PushDeviceRequest(device));
  }

  @override
  Future<void> unregister() async {
    await _remote.delete(await _installationId.read());
    await forget();
  }

  @override
  Future<void> forget() => _prefs.remove(StorageKeys.pushDeviceRegistered);
}
