/// Разрешены ли уведомления на устройстве (для строки канала S-27).
abstract class PushPermissionSource {
  /// `true` — разрешены (`authorized`, `provisional`, `ephemeral`).
  Future<bool> isGranted();
}
