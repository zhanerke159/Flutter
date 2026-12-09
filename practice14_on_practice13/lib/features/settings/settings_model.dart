import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._avatarPath,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;

  /// Host picked by a tester at runtime. Always null in release builds:
  /// main.dart only reads it under kDebugMode.
  String? get devHost => _devHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatarPath(String? path) async {
    _avatarPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove('avatarPath');
    } else {
      await _prefs.setString('avatarPath', path);
    }
  }

  /// Debug only. The new host is used after the app restarts,
  /// because the ApiClient is created once in main().
  Future<void> setDevHost(String? host) async {
    _devHost = host;
    notifyListeners();
    if (host == null || host.isEmpty) {
      await _prefs.remove('devHost');
    } else {
      await _prefs.setString('devHost', host);
    }
  }
}
