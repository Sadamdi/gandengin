import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan tema pengguna, disimpan di HP.
class ThemeSetting extends ValueNotifier<ThemeMode> {
  ThemeSetting() : super(ThemeMode.system);

  static const _key = 'theme';

  Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    value = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> choose(ThemeMode mode) async {
    value = mode;
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }
}
