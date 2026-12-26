import 'package:mentorix_app/features/health/domain/entities/health_day.dart';

/// Apple Health / Health Connect на телефоне. Бросает только `HealthFailure`.
abstract class HealthDeviceSource {
  /// Показывает системный запрос разрешений.
  Future<void> requestAccess();

  /// Каждый день от [from] до [to] включительно, в том числе пустые.
  Future<List<HealthDay>> readDays(DateTime from, DateTime to);
}
