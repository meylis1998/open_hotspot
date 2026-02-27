import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  static const _keyAutoStartHotspot = 'auto_start_hotspot';
  static const _keyMinimizeToTray = 'minimize_to_tray';
  static const _keyStartWithWindows = 'start_with_windows';
  static const _keyThemeMode = 'theme_mode';
  static const _keyLastSsid = 'last_ssid';
  static const _keyLastPassword = 'last_password';

  @override
  Future<bool> getAutoStartHotspot() async {
    return _prefs.getBool(_keyAutoStartHotspot) ?? false;
  }

  @override
  Future<void> setAutoStartHotspot(bool value) async {
    await _prefs.setBool(_keyAutoStartHotspot, value);
  }

  @override
  Future<bool> getMinimizeToTray() async {
    return _prefs.getBool(_keyMinimizeToTray) ?? true;
  }

  @override
  Future<void> setMinimizeToTray(bool value) async {
    await _prefs.setBool(_keyMinimizeToTray, value);
  }

  @override
  Future<bool> getStartWithWindows() async {
    return _prefs.getBool(_keyStartWithWindows) ?? false;
  }

  @override
  Future<void> setStartWithWindows(bool value) async {
    await _prefs.setBool(_keyStartWithWindows, value);
  }

  @override
  Future<String> getThemeMode() async {
    return _prefs.getString(_keyThemeMode) ?? 'system';
  }

  @override
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_keyThemeMode, mode);
  }

  @override
  Future<String> getLastSsid() async {
    return _prefs.getString(_keyLastSsid) ?? 'OpenHotspot';
  }

  @override
  Future<void> setLastSsid(String ssid) async {
    await _prefs.setString(_keyLastSsid, ssid);
  }

  @override
  Future<String> getLastPassword() async {
    return _prefs.getString(_keyLastPassword) ?? '12345678';
  }

  @override
  Future<void> setLastPassword(String password) async {
    await _prefs.setString(_keyLastPassword, password);
  }
}
