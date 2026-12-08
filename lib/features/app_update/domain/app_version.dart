/// «1.3.2» сравнивается по частям: 1.10.0 новее 1.9.9. Часть не-число
/// считается нулём, поэтому битая строка никого не блокирует. Суффикс сборки
/// (`+5`) не учитывается. Из Addicted Gym (`app_version.dart`).
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .trim()
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final x = parts(a);
  final y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

/// Нужно ли обновление (MOB-8.2): текущая версия ниже минимальной из
/// `min_supported_version`. Пустая минимальная — обновление не требуется.
bool isUpdateRequired({required String current, required String minimum}) =>
    minimum.trim().isNotEmpty && compareVersions(current, minimum) < 0;
