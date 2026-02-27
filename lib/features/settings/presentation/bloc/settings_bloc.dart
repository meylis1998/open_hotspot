import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

export 'settings_event.dart';
export 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsBlocState> {
  final SettingsRepository _repository;

  SettingsBloc(this._repository) : super(const SettingsBlocState()) {
    on<SettingsLoaded>(_onLoaded);
    on<SettingsAutoStartChanged>(_onAutoStartChanged);
    on<SettingsMinimizeToTrayChanged>(_onMinimizeToTrayChanged);
    on<SettingsStartWithWindowsChanged>(_onStartWithWindowsChanged);
    on<SettingsThemeModeChanged>(_onThemeModeChanged);
  }

  Future<void> _onLoaded(
    SettingsLoaded event,
    Emitter<SettingsBlocState> emit,
  ) async {
    final autoStart = await _repository.getAutoStartHotspot();
    final minimizeToTray = await _repository.getMinimizeToTray();
    final startWithWindows = await _repository.getStartWithWindows();
    final themeMode = await _repository.getThemeMode();
    final lastSsid = await _repository.getLastSsid();
    final lastPassword = await _repository.getLastPassword();

    emit(SettingsBlocState(
      autoStartHotspot: autoStart,
      minimizeToTray: minimizeToTray,
      startWithWindows: startWithWindows,
      themeMode: themeMode,
      lastSsid: lastSsid,
      lastPassword: lastPassword,
      isLoaded: true,
    ));
  }

  Future<void> _onAutoStartChanged(
    SettingsAutoStartChanged event,
    Emitter<SettingsBlocState> emit,
  ) async {
    await _repository.setAutoStartHotspot(event.value);
    emit(state.copyWith(autoStartHotspot: event.value));
  }

  Future<void> _onMinimizeToTrayChanged(
    SettingsMinimizeToTrayChanged event,
    Emitter<SettingsBlocState> emit,
  ) async {
    await _repository.setMinimizeToTray(event.value);
    emit(state.copyWith(minimizeToTray: event.value));
  }

  Future<void> _onStartWithWindowsChanged(
    SettingsStartWithWindowsChanged event,
    Emitter<SettingsBlocState> emit,
  ) async {
    await _repository.setStartWithWindows(event.value);
    emit(state.copyWith(startWithWindows: event.value));
  }

  Future<void> _onThemeModeChanged(
    SettingsThemeModeChanged event,
    Emitter<SettingsBlocState> emit,
  ) async {
    await _repository.setThemeMode(event.mode);
    emit(state.copyWith(themeMode: event.mode));
  }
}
