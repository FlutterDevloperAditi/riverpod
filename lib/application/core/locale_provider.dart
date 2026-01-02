import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_keys.dart';
import '../di/di_providers.dart';

/// Manages the current [Locale] and persists the language code to Hive.
class LocaleNotifier extends StateNotifier<Locale> {
  final Box _box;

  LocaleNotifier(this._box) : super(const Locale('en')) {
    final code = _box.get(AppKeys.storageKeyLocale) as String?;
    if (code != null) {
      state = Locale(code);
    }
  }

  void updateLocale(Locale locale) {
    state = locale;
    _box.put(AppKeys.storageKeyLocale, locale.languageCode);
  }
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final box = ref.watch(appBoxProvider);
  return LocaleNotifier(box);
});


