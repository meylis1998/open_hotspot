import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/bandwidth_repository.dart';
import 'bandwidth_event.dart';
import 'bandwidth_state.dart';

export 'bandwidth_event.dart';
export 'bandwidth_state.dart';

class BandwidthBloc extends Bloc<BandwidthEvent, BandwidthBlocState> {
  final BandwidthRepository _repository;
  StreamSubscription? _bandwidthSubscription;

  static const _maxHistorySize = 60;

  BandwidthBloc(this._repository) : super(const BandwidthBlocState()) {
    on<BandwidthStartMonitoring>(_onStartMonitoring);
    on<BandwidthStopMonitoring>(_onStopMonitoring);
    on<BandwidthDataReceived>(_onDataReceived);
  }

  Future<void> _onStartMonitoring(
    BandwidthStartMonitoring event,
    Emitter<BandwidthBlocState> emit,
  ) async {
    if (state.isMonitoring) return;

    await _repository.startMonitoring(interfaceIndex: event.interfaceIndex);

    _bandwidthSubscription = _repository.onBandwidthUpdate.listen(
      (info) => add(BandwidthDataReceived(info)),
    );

    emit(state.copyWith(isMonitoring: true));
  }

  Future<void> _onStopMonitoring(
    BandwidthStopMonitoring event,
    Emitter<BandwidthBlocState> emit,
  ) async {
    await _bandwidthSubscription?.cancel();
    _bandwidthSubscription = null;
    await _repository.stopMonitoring();

    emit(const BandwidthBlocState());
  }

  void _onDataReceived(
    BandwidthDataReceived event,
    Emitter<BandwidthBlocState> emit,
  ) {
    final info = event.info;
    final updatedHistory = [
      ...state.history,
      info,
    ];

    // Keep a rolling window of _maxHistorySize samples
    if (updatedHistory.length > _maxHistorySize) {
      updatedHistory.removeRange(0, updatedHistory.length - _maxHistorySize);
    }

    emit(state.copyWith(
      currentInfo: info,
      peakUploadRate: max(state.peakUploadRate, info.uploadRate),
      peakDownloadRate: max(state.peakDownloadRate, info.downloadRate),
      history: updatedHistory,
    ));
  }

  @override
  Future<void> close() {
    _bandwidthSubscription?.cancel();
    return super.close();
  }
}
