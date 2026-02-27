import 'package:hotspot_platform/hotspot_platform.dart';

import '../../domain/repositories/bandwidth_repository.dart';

class BandwidthRepositoryImpl implements BandwidthRepository {
  final HotspotService _service;

  BandwidthRepositoryImpl(this._service);

  @override
  Future<bool> startMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  }) {
    return _service.startBandwidthMonitoring(
      interfaceIndex: interfaceIndex,
      intervalMs: intervalMs,
    );
  }

  @override
  Future<bool> stopMonitoring() {
    return _service.stopBandwidthMonitoring();
  }

  @override
  Stream<BandwidthInfo> get onBandwidthUpdate {
    return _service.onBandwidthUpdate;
  }
}
