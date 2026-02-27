import 'package:hotspot_platform/hotspot_platform.dart';

import '../../domain/repositories/hotspot_repository.dart';

class HotspotRepositoryImpl implements HotspotRepository {
  final HotspotService _service;

  HotspotRepositoryImpl(this._service);

  @override
  Future<Map<String, bool>> checkCapability() {
    return _service.checkCapability();
  }

  @override
  Future<bool> configureHotspot({
    required String ssid,
    required String password,
    required WifiBand band,
  }) {
    return _service.configureHotspot(
      HotspotConfig(ssid: ssid, password: password, band: band),
    );
  }

  @override
  Future<HotspotState> startHotspot({bool useFallback = false}) {
    return _service.startHotspot(useFallback: useFallback);
  }

  @override
  Future<bool> stopHotspot() {
    return _service.stopHotspot();
  }
}
