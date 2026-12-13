import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, this.dark, this.city, this.avatar, [this.devHost]);

  /// shared_preferences key of the developer-only host override.
  static const devHostKey = 'devApiHost';

  final SharedPreferencesAsync _prefs;
  bool dark;
  String? city;
  String? avatar;

  /// Host picked by a tester in debug builds; null = the build's Env.host.
  /// Applied on the next app start (ApiClient is built once in main.dart).
  String? devHost;

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    city = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setAvatar(String path) async {
    await _prefs.setString('avatarPath', path);
    avatar = path;
    notifyListeners();
  }

  Future<void> setDevHost(String? value) async {
    devHost = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove(devHostKey);
    } else {
      await _prefs.setString(devHostKey, value);
    }
  }
}
