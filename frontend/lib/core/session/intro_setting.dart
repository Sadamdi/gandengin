import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sudahkah perkenalan dilihat di HP ini. `null` selama belum dibaca.
class IntroSetting extends ValueNotifier<bool?> {
  IntroSetting() : super(null);

  static const key = 'intro_seen';

  Future<void> load() async =>
      value = (await SharedPreferences.getInstance()).getBool(key) ?? false;

  Future<void> finish() async {
    value = true;
    await (await SharedPreferences.getInstance()).setBool(key, true);
  }
}
