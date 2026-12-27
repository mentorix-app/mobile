import 'package:flutter/material.dart';

/// Вид элементов под платформу: iOS и macOS — Cupertino, остальные — Material.
/// Платформа берётся из темы, а не из `Platform`: в тестах её можно переключать.
abstract final class AppPlatform {
  static bool isCupertino(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };
}
