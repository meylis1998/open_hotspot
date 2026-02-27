import 'hotspot_platform_platform_interface.dart';
import 'src/models/models.dart';

export 'src/models/models.dart';

class HotspotService {
  HotspotService._();
  static final HotspotService _instance = HotspotService._();
  factory HotspotService() => _instance;

  Future<Map<String, bool>> checkCapability() {
    return HotspotPlatformInterface.instance.checkCapability();
  }

  Future<bool> configureHotspot(HotspotConfig config) {
    return HotspotPlatformInterface.instance.configureHotspot(config);
  }

  Future<HotspotState> startHotspot({bool useFallback = false}) {
    return HotspotPlatformInterface.instance
        .startHotspot(useFallback: useFallback);
  }

  Future<bool> stopHotspot() {
    return HotspotPlatformInterface.instance.stopHotspot();
  }

  Future<List<ConnectedClient>> getConnectedClients() {
    return HotspotPlatformInterface.instance.getConnectedClients();
  }

  Future<bool> startBandwidthMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  }) {
    return HotspotPlatformInterface.instance.startBandwidthMonitoring(
      interfaceIndex: interfaceIndex,
      intervalMs: intervalMs,
    );
  }

  Future<bool> stopBandwidthMonitoring() {
    return HotspotPlatformInterface.instance.stopBandwidthMonitoring();
  }

  Stream<BandwidthInfo> get onBandwidthUpdate {
    return HotspotPlatformInterface.instance.onBandwidthUpdate;
  }

  Stream<List<ConnectedClient>> get onClientListChanged {
    return HotspotPlatformInterface.instance.onClientListChanged;
  }

  Future<String?> getPlatformVersion() {
    return HotspotPlatformInterface.instance.getPlatformVersion();
  }
}
