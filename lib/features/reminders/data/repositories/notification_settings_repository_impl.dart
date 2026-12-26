import 'package:mentorix_app/features/reminders/data/datasources/notification_settings_remote_data_source.dart';
import 'package:mentorix_app/features/reminders/domain/entities/notification_category.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/notification_settings_repository.dart';

class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  NotificationSettingsRepositoryImpl(this._remote);

  final NotificationSettingsRemoteDataSource _remote;

  @override
  Future<Map<NotificationCategory, bool>> load() => _remote.get();

  @override
  Future<Map<NotificationCategory, bool>> save(
    Map<NotificationCategory, bool> categories,
  ) => _remote.put(categories);
}
