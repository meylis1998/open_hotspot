import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_hotspot/features/settings/domain/repositories/settings_repository.dart';
import 'package:open_hotspot/features/settings/presentation/bloc/settings_bloc.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository mockRepository;

  setUp(() {
    mockRepository = MockSettingsRepository();
  });

  group('SettingsBloc', () {
    test('initial state is correct', () {
      final bloc = SettingsBloc(mockRepository);

      expect(bloc.state.autoStartHotspot, false);
      expect(bloc.state.minimizeToTray, true);
      expect(bloc.state.startWithWindows, false);
      expect(bloc.state.themeMode, 'system');
      expect(bloc.state.isLoaded, false);

      bloc.close();
    });

    blocTest<SettingsBloc, SettingsBlocState>(
      'loads all settings on SettingsLoaded',
      build: () {
        when(() => mockRepository.getAutoStartHotspot()).thenAnswer((_) async => true);
        when(() => mockRepository.getMinimizeToTray()).thenAnswer((_) async => false);
        when(() => mockRepository.getStartWithWindows()).thenAnswer((_) async => true);
        when(() => mockRepository.getThemeMode()).thenAnswer((_) async => 'dark');
        when(() => mockRepository.getLastSsid()).thenAnswer((_) async => 'SavedNet');
        when(() => mockRepository.getLastPassword()).thenAnswer((_) async => 'savedpass');
        return SettingsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const SettingsLoaded()),
      expect: () => [
        isA<SettingsBlocState>()
            .having((s) => s.autoStartHotspot, 'autoStart', true)
            .having((s) => s.minimizeToTray, 'minimizeToTray', false)
            .having((s) => s.startWithWindows, 'startWithWindows', true)
            .having((s) => s.themeMode, 'themeMode', 'dark')
            .having((s) => s.lastSsid, 'lastSsid', 'SavedNet')
            .having((s) => s.lastPassword, 'lastPassword', 'savedpass')
            .having((s) => s.isLoaded, 'isLoaded', true),
      ],
    );

    blocTest<SettingsBloc, SettingsBlocState>(
      'saves and emits when auto-start changed',
      build: () {
        when(() => mockRepository.setAutoStartHotspot(true))
            .thenAnswer((_) async {});
        return SettingsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const SettingsAutoStartChanged(true)),
      expect: () => [
        isA<SettingsBlocState>().having((s) => s.autoStartHotspot, 'autoStart', true),
      ],
      verify: (_) {
        verify(() => mockRepository.setAutoStartHotspot(true)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsBlocState>(
      'saves and emits when theme mode changed',
      build: () {
        when(() => mockRepository.setThemeMode('dark')).thenAnswer((_) async {});
        return SettingsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const SettingsThemeModeChanged('dark')),
      expect: () => [
        isA<SettingsBlocState>().having((s) => s.themeMode, 'themeMode', 'dark'),
      ],
      verify: (_) {
        verify(() => mockRepository.setThemeMode('dark')).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsBlocState>(
      'saves and emits when minimize-to-tray changed',
      build: () {
        when(() => mockRepository.setMinimizeToTray(false))
            .thenAnswer((_) async {});
        return SettingsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const SettingsMinimizeToTrayChanged(false)),
      expect: () => [
        isA<SettingsBlocState>().having((s) => s.minimizeToTray, 'minimizeToTray', false),
      ],
    );

    blocTest<SettingsBloc, SettingsBlocState>(
      'saves and emits when start-with-windows changed',
      build: () {
        when(() => mockRepository.setStartWithWindows(true))
            .thenAnswer((_) async {});
        return SettingsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const SettingsStartWithWindowsChanged(true)),
      expect: () => [
        isA<SettingsBlocState>().having((s) => s.startWithWindows, 'startWithWindows', true),
      ],
    );
  });
}
