import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_hotspot/features/hotspot/domain/repositories/hotspot_repository.dart';
import 'package:open_hotspot/features/hotspot/presentation/bloc/hotspot_bloc.dart';

class MockHotspotRepository extends Mock implements HotspotRepository {}

void main() {
  late MockHotspotRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(WifiBand.any);
  });

  setUp(() {
    mockRepository = MockHotspotRepository();
  });

  group('HotspotBloc', () {
    test('initial state is correct', () {
      final bloc = HotspotBloc(mockRepository);

      expect(bloc.state.status, HotspotStatus.initial);
      expect(bloc.state.ssid, 'OpenHotspot');
      expect(bloc.state.password, '12345678');
      expect(bloc.state.band, WifiBand.any);
      expect(bloc.state.clientCount, 0);
      expect(bloc.state.uptime, Duration.zero);

      bloc.close();
    });

    blocTest<HotspotBloc, HotspotBlocState>(
      'emits [loading, running] when start succeeds',
      setUp: () {
        when(() => mockRepository.configureHotspot(
              ssid: any(named: 'ssid'),
              password: any(named: 'password'),
              band: any(named: 'band'),
            )).thenAnswer((_) async => true);
        when(() => mockRepository.startHotspot(
                useFallback: any(named: 'useFallback')))
            .thenAnswer((_) async => const HotspotState(
                  isRunning: true,
                  clientCount: 0,
                  ssid: 'TestNet',
                  password: 'pass1234',
                  band: WifiBand.any,
                ));
      },
      build: () => HotspotBloc(mockRepository),
      act: (bloc) => bloc.add(const HotspotStartRequested(
        ssid: 'TestNet',
        password: 'pass1234',
      )),
      expect: () => [
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.loading),
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.running)
            .having((s) => s.ssid, 'ssid', 'TestNet'),
      ],
      verify: (_) {
        verify(() => mockRepository.configureHotspot(
              ssid: 'TestNet',
              password: 'pass1234',
              band: WifiBand.any,
            )).called(1);
        verify(() => mockRepository.startHotspot(useFallback: false)).called(1);
      },
    );

    blocTest<HotspotBloc, HotspotBlocState>(
      'emits [loading, error] when start fails',
      setUp: () {
        when(() => mockRepository.configureHotspot(
              ssid: any(named: 'ssid'),
              password: any(named: 'password'),
              band: any(named: 'band'),
            )).thenThrow(Exception('No WiFi adapter'));
      },
      build: () => HotspotBloc(mockRepository),
      act: (bloc) => bloc.add(const HotspotStartRequested(
        ssid: 'Test',
        password: 'pass',
      )),
      expect: () => [
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.loading),
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.error)
            .having((s) => s.errorMessage, 'errorMessage',
                contains('No WiFi adapter')),
      ],
    );

    blocTest<HotspotBloc, HotspotBlocState>(
      'emits [loading, stopped] when stop succeeds',
      setUp: () {
        when(() => mockRepository.stopHotspot())
            .thenAnswer((_) async => true);
      },
      build: () => HotspotBloc(mockRepository),
      seed: () => const HotspotBlocState(status: HotspotStatus.running),
      act: (bloc) => bloc.add(const HotspotStopRequested()),
      expect: () => [
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.loading),
        isA<HotspotBlocState>()
            .having((s) => s.status, 'status', HotspotStatus.stopped)
            .having((s) => s.clientCount, 'clientCount', 0),
      ],
    );

    blocTest<HotspotBloc, HotspotBlocState>(
      'emits updated config when configure requested',
      build: () => HotspotBloc(mockRepository),
      act: (bloc) => bloc.add(const HotspotConfigureRequested(
        ssid: 'NewSSID',
        password: 'NewPass',
        band: WifiBand.band5ghz,
      )),
      expect: () => [
        isA<HotspotBlocState>()
            .having((s) => s.ssid, 'ssid', 'NewSSID')
            .having((s) => s.password, 'password', 'NewPass')
            .having((s) => s.band, 'band', WifiBand.band5ghz),
      ],
    );

    blocTest<HotspotBloc, HotspotBlocState>(
      'emits capability info when check capability succeeds',
      setUp: () {
        when(() => mockRepository.checkCapability()).thenAnswer(
            (_) async => {'hasModernApi': true, 'hasWifiAdapter': true});
      },
      build: () => HotspotBloc(mockRepository),
      act: (bloc) => bloc.add(const HotspotCheckCapabilityRequested()),
      expect: () => [
        isA<HotspotBlocState>()
            .having((s) => s.hasModernApi, 'hasModernApi', true)
            .having((s) => s.hasWifiAdapter, 'hasWifiAdapter', true),
      ],
    );

    blocTest<HotspotBloc, HotspotBlocState>(
      'ignores start when already loading',
      build: () => HotspotBloc(mockRepository),
      seed: () => const HotspotBlocState(status: HotspotStatus.loading),
      act: (bloc) => bloc.add(const HotspotStartRequested(
        ssid: 'Test',
        password: 'pass',
      )),
      expect: () => [],
    );
  });
}
