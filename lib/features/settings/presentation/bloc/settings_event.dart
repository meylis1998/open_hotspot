import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class SettingsLoaded extends SettingsEvent {
  const SettingsLoaded();
}

class SettingsAutoStartChanged extends SettingsEvent {
  final bool value;

  const SettingsAutoStartChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SettingsMinimizeToTrayChanged extends SettingsEvent {
  final bool value;

  const SettingsMinimizeToTrayChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SettingsStartWithWindowsChanged extends SettingsEvent {
  final bool value;

  const SettingsStartWithWindowsChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SettingsThemeModeChanged extends SettingsEvent {
  final String mode;

  const SettingsThemeModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}
