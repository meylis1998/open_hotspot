import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/hotspot_repository.dart';
import 'hotspot_event.dart';
import 'hotspot_state.dart';

export 'hotspot_event.dart';
export 'hotspot_state.dart';

class _HotspotUptimeTick extends HotspotEvent {
  const _HotspotUptimeTick();

  @override
  List<Object?> get props => [];
}

class HotspotBloc extends Bloc<HotspotEvent, HotspotBlocState> {
  final HotspotRepository _repository;
  Timer? _uptimeTimer;

  HotspotBloc(this._repository) : super(const HotspotBlocState()) {
    on<HotspotStartRequested>(_onStartRequested);
    on<HotspotStopRequested>(_onStopRequested);
    on<HotspotConfigureRequested>(_onConfigureRequested);
    on<HotspotCheckCapabilityRequested>(_onCheckCapability);
    on<_HotspotUptimeTick>(_onUptimeTick);
  }

  Future<void> _onStartRequested(
    HotspotStartRequested event,
    Emitter<HotspotBlocState> emit,
  ) async {
    if (state.status == HotspotStatus.loading) return;

    emit(state.copyWith(status: HotspotStatus.loading));

    try {
      await _repository.configureHotspot(
        ssid: event.ssid,
        password: event.password,
        band: event.band,
      );

      final result = await _repository.startHotspot(
        useFallback: event.useFallback,
      );

      emit(state.copyWith(
        status: HotspotStatus.running,
        ssid: result.ssid,
        password: result.password,
        band: result.band,
        clientCount: result.clientCount,
        uptime: Duration.zero,
      ));

      _startUptimeTimer();
    } catch (e) {
      emit(state.copyWith(
        status: HotspotStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onStopRequested(
    HotspotStopRequested event,
    Emitter<HotspotBlocState> emit,
  ) async {
    if (state.status == HotspotStatus.loading) return;

    emit(state.copyWith(status: HotspotStatus.loading));

    try {
      await _repository.stopHotspot();
      _stopUptimeTimer();
      emit(state.copyWith(
        status: HotspotStatus.stopped,
        clientCount: 0,
        uptime: Duration.zero,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HotspotStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onConfigureRequested(
    HotspotConfigureRequested event,
    Emitter<HotspotBlocState> emit,
  ) {
    emit(state.copyWith(
      ssid: event.ssid,
      password: event.password,
      band: event.band,
    ));
  }

  Future<void> _onCheckCapability(
    HotspotCheckCapabilityRequested event,
    Emitter<HotspotBlocState> emit,
  ) async {
    try {
      final caps = await _repository.checkCapability();
      emit(state.copyWith(
        hasModernApi: caps['hasModernApi'] ?? false,
        hasWifiAdapter: caps['hasWifiAdapter'] ?? false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HotspotStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onUptimeTick(
    _HotspotUptimeTick event,
    Emitter<HotspotBlocState> emit,
  ) {
    if (state.status == HotspotStatus.running) {
      emit(state.copyWith(
        uptime: state.uptime + const Duration(seconds: 1),
      ));
    }
  }

  void _startUptimeTimer() {
    _stopUptimeTimer();
    _uptimeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const _HotspotUptimeTick());
    });
  }

  void _stopUptimeTimer() {
    _uptimeTimer?.cancel();
    _uptimeTimer = null;
  }

  @override
  Future<void> close() {
    _stopUptimeTimer();
    return super.close();
  }
}
