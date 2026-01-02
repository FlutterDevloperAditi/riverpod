import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_keys.dart';
import '../di/di_providers.dart';

/// Manages the current [ThemeMode] for the whole app and persists it to Hive.
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final Box _box;

  ThemeNotifier(this._box) : super(ThemeMode.system) {
    final raw = _box.get(AppKeys.storageKeyThemeMode) as String?;
    if (raw != null) {
      state = ThemeMode.values.firstWhere(
        (e) => e.name == raw,
        orElse: () => ThemeMode.system,
      );
    }
  }

  void updateTheme(ThemeMode mode) {
    state = mode;
    _box.put(AppKeys.storageKeyThemeMode, mode.name);
  }
}

final themeProvider =
    StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final box = ref.watch(appBoxProvider);
  return ThemeNotifier(box);
});


