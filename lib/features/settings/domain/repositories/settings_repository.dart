abstract class SettingsRepository {
  Future<bool> getAutoStartHotspot();
  Future<void> setAutoStartHotspot(bool value);
  Future<bool> getMinimizeToTray();
  Future<void> setMinimizeToTray(bool value);
  Future<bool> getStartWithWindows();
  Future<void> setStartWithWindows(bool value);
  Future<String> getThemeMode();
  Future<void> setThemeMode(String mode);
  Future<String> getLastSsid();
  Future<void> setLastSsid(String ssid);
  Future<String> getLastPassword();
  Future<void> setLastPassword(String password);
}
