import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Read in main() before runApp, so the first frame already has the right
/// theme (no flash of light mode).
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required bool dark,
    String? defaultRegion,
    String? avatarPath,
  }) : _dark = dark,
       _defaultRegion = defaultRegion,
       _avatarPath = avatarPath;

  static const darkKey = 'darkMode';
  static const regionKey = 'defaultRegion';
  static const avatarKey = 'avatarPath';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _defaultRegion;
  String? _avatarPath;

  bool get dark => _dark;
  String? get defaultRegion => _defaultRegion;
  String? get avatarPath => _avatarPath;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> setDefaultRegion(String? region) async {
    _defaultRegion = region;
    notifyListeners();
    await _write(regionKey, region);
  }

  Future<void> setAvatarPath(String? path) async {
    _avatarPath = path;
    notifyListeners();
    await _write(avatarKey, path);
  }

  Future<void> _write(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }
}
