/// Страница приложения в сторе для экрана «Обновите приложение» (S-30).
/// iOS — `--dart-define=APP_STORE_URL=https://apps.apple.com/app/id…` (id
/// известен после создания записи в App Store Connect).
abstract final class StoreConfig {
  static const iosUrl = String.fromEnvironment(
    'APP_STORE_URL',
    defaultValue: 'https://apps.apple.com/search?term=Mentorix',
  );
  static const androidUrl =
      'https://play.google.com/store/apps/details?id=com.mentorix.mobile';
}
