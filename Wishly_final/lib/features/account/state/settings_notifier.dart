import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// R20: dark mode, the default catalogue filter and the photo path —
/// small, non-secret values → shared_preferences. Read BEFORE runApp
/// (see [load]) so the first frame already has the right theme.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(
    this._prefs, {
    required bool dark,
    String? defaultCategory,
    String? avatarPath,
    bool onboardingDone = false,
  })  : _dark = dark,
        _onboardingDone = onboardingDone,
        _defaultCategory = defaultCategory,
        _avatarPath = avatarPath;

  static const darkKey = 'darkMode';
  static const categoryKey = 'defaultCategory';
  static const avatarKey = 'avatarPath';
  static const onboardingKey = 'onboardingDone';

  /// Called in main() before runApp: no flash of the wrong theme.
  static Future<SettingsNotifier> load(SharedPreferencesAsync prefs) async =>
      SettingsNotifier(
        prefs,
        dark: await prefs.getBool(darkKey) ?? false,
        defaultCategory: await prefs.getString(categoryKey),
        avatarPath: await prefs.getString(avatarKey),
        onboardingDone: await prefs.getBool(onboardingKey) ?? false,
      );

  final SharedPreferencesAsync _prefs;
  bool _dark;
  bool _onboardingDone;
  String? _defaultCategory;
  String? _avatarPath;

  bool get dark => _dark;

  /// F2: false → the very first launch starts with the onboarding slides.
  bool get onboardingDone => _onboardingDone;

  Future<void> setOnboardingDone(bool value) async {
    _onboardingDone = value;
    notifyListeners();
    await _prefs.setBool(onboardingKey, value);
  }

  String? get defaultCategory => _defaultCategory;

  /// A file in getApplicationDocumentsDirectory() — never the temp dir (R32).
  String? get avatarPath => _avatarPath;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> setDefaultCategory(String? value) async {
    _defaultCategory = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove(categoryKey);
    } else {
      await _prefs.setString(categoryKey, value);
    }
  }

  Future<void> setAvatar(String path) async {
    await _prefs.setString(avatarKey, path);
    _avatarPath = path;
    notifyListeners();
  }
}
