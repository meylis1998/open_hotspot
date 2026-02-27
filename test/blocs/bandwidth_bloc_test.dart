import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_hotspot/features/bandwidth/domain/repositories/bandwidth_repository.dart';
import 'package:open_hotspot/features/bandwidth/presentation/bloc/bandwidth_bloc.dart';

class MockBandwidthRepository extends Mock implements BandwidthRepository {}

void main() {
  late MockBandwidthRepository mockRepository;
  late StreamController<BandwidthInfo> bandwidthController;

  setUp(() {
    mockRepository = MockBandwidthRepository();
    bandwidthController = StreamController<BandwidthInfo>.broadcast();
    when(() => mockRepository.onBandwidthUpdate)
        .thenAnswer((_) => bandwidthController.stream);
  });

  tearDown(() {
    bandwidthController.close();
  });

  group('BandwidthBloc', () {
    test('initial state is correct', () {
      final bloc = BandwidthBloc(mockRepository);

      expect(bloc.state.isMonitoring, false);
      expect(bloc.state.currentInfo, isNull);
      expect(bloc.state.peakUploadRate, 0);
      expect(bloc.state.peakDownloadRate, 0);
      expect(bloc.state.history, isEmpty);

      bloc.close();
    });

    blocTest<BandwidthBloc, BandwidthBlocState>(
      'starts monitoring and receives data',
      build: () {
        when(() => mockRepository.startMonitoring(
              interfaceIndex: any(named: 'interfaceIndex'),
            )).thenAnswer((_) async => true);
        return BandwidthBloc(mockRepository);
      },
      act: (bloc) async {
        bloc.add(const BandwidthStartMonitoring(interfaceIndex: 1));
        await Future.delayed(Duration.zero);
        bandwidthController.add(const BandwidthInfo(
          uploadRate: 1024,
          downloadRate: 2048,
          totalUpload: 10000,
          totalDownload: 20000,
        ));
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        isA<BandwidthBlocState>().having((s) => s.isMonitoring, 'isMonitoring', true),
        isA<BandwidthBlocState>()
            .having((s) => s.currentInfo?.uploadRate, 'uploadRate', 1024)
            .having((s) => s.currentInfo?.downloadRate, 'downloadRate', 2048)
            .having((s) => s.history.length, 'history length', 1),
      ],
    );

    blocTest<BandwidthBloc, BandwidthBlocState>(
      'tracks peak rates',
      build: () => BandwidthBloc(mockRepository),
      seed: () => const BandwidthBlocState(
        isMonitoring: true,
        peakUploadRate: 500,
        peakDownloadRate: 1000,
      ),
      act: (bloc) {
        bloc.add(const BandwidthDataReceived(BandwidthInfo(
          uploadRate: 2000,
          downloadRate: 500,
          totalUpload: 0,
          totalDownload: 0,
        )));
      },
      expect: () => [
        isA<BandwidthBlocState>()
            .having((s) => s.peakUploadRate, 'peakUpload', 2000)
            .having((s) => s.peakDownloadRate, 'peakDownload', 1000),
      ],
    );

    blocTest<BandwidthBloc, BandwidthBlocState>(
      'maintains rolling 60-sample window',
      build: () => BandwidthBloc(mockRepository),
      seed: () => BandwidthBlocState(
        isMonitoring: true,
        history: List.generate(
          60,
          (i) => BandwidthInfo(
            uploadRate: i.toDouble(),
            downloadRate: i.toDouble(),
            totalUpload: i,
            totalDownload: i,
          ),
        ),
      ),
      act: (bloc) {
        bloc.add(const BandwidthDataReceived(BandwidthInfo(
          uploadRate: 999,
          downloadRate: 999,
          totalUpload: 999,
          totalDownload: 999,
        )));
      },
      expect: () => [
        isA<BandwidthBlocState>()
            .having((s) => s.history.length, 'history length', 60)
            .having((s) => s.history.last.uploadRate, 'last upload', 999),
      ],
    );

    blocTest<BandwidthBloc, BandwidthBlocState>(
      'resets state when stop monitoring',
      build: () {
        when(() => mockRepository.stopMonitoring())
            .thenAnswer((_) async => true);
        return BandwidthBloc(mockRepository);
      },
      seed: () => const BandwidthBlocState(
        isMonitoring: true,
        peakUploadRate: 1000,
      ),
      act: (bloc) => bloc.add(const BandwidthStopMonitoring()),
      expect: () => [
        const BandwidthBlocState(),
      ],
    );
  });
}
