import 'package:equatable/equatable.dart';

class SettingsBlocState extends Equatable {
  final bool autoStartHotspot;
  final bool minimizeToTray;
  final bool startWithWindows;
  final String themeMode;
  final String lastSsid;
  final String lastPassword;
  final bool isLoaded;

  const SettingsBlocState({
    this.autoStartHotspot = false,
    this.minimizeToTray = true,
    this.startWithWindows = false,
    this.themeMode = 'system',
    this.lastSsid = 'OpenHotspot',
    this.lastPassword = '12345678',
    this.isLoaded = false,
  });

  SettingsBlocState copyWith({
    bool? autoStartHotspot,
    bool? minimizeToTray,
    bool? startWithWindows,
    String? themeMode,
    String? lastSsid,
    String? lastPassword,
    bool? isLoaded,
  }) {
    return SettingsBlocState(
      autoStartHotspot: autoStartHotspot ?? this.autoStartHotspot,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      startWithWindows: startWithWindows ?? this.startWithWindows,
      themeMode: themeMode ?? this.themeMode,
      lastSsid: lastSsid ?? this.lastSsid,
      lastPassword: lastPassword ?? this.lastPassword,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  @override
  List<Object?> get props => [
        autoStartHotspot,
        minimizeToTray,
        startWithWindows,
        themeMode,
        lastSsid,
        lastPassword,
        isLoaded,
      ];
}
