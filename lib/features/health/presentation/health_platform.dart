import 'package:flutter/material.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Apple Health на iOS, Health Connect на Android.
abstract final class HealthPlatform {
  static bool isIos(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS;

  static String name(BuildContext context, AppLocalizations l10n) =>
      isIos(context) ? l10n.profileHealthApple : l10n.profileHealthConnect;
}
