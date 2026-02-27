import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'hotspot_platform_method_channel.dart';
import 'src/models/models.dart';

abstract class HotspotPlatformInterface extends PlatformInterface {
  HotspotPlatformInterface() : super(token: _token);

  static final Object _token = Object();

  static HotspotPlatformInterface _instance = MethodChannelHotspotPlatform();

  static HotspotPlatformInterface get instance => _instance;

  static set instance(HotspotPlatformInterface instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<Map<String, bool>> checkCapability() {
    throw UnimplementedError('checkCapability() has not been implemented.');
  }

  Future<bool> configureHotspot(HotspotConfig config) {
    throw UnimplementedError('configureHotspot() has not been implemented.');
  }

  Future<HotspotState> startHotspot({bool useFallback = false}) {
    throw UnimplementedError('startHotspot() has not been implemented.');
  }

  Future<bool> stopHotspot() {
    throw UnimplementedError('stopHotspot() has not been implemented.');
  }

  Future<List<ConnectedClient>> getConnectedClients() {
    throw UnimplementedError('getConnectedClients() has not been implemented.');
  }

  Future<bool> startBandwidthMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  }) {
    throw UnimplementedError(
      'startBandwidthMonitoring() has not been implemented.',
    );
  }

  Future<bool> stopBandwidthMonitoring() {
    throw UnimplementedError(
      'stopBandwidthMonitoring() has not been implemented.',
    );
  }

  Stream<BandwidthInfo> get onBandwidthUpdate {
    throw UnimplementedError('onBandwidthUpdate has not been implemented.');
  }

  Stream<List<ConnectedClient>> get onClientListChanged {
    throw UnimplementedError('onClientListChanged has not been implemented.');
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion() has not been implemented.');
  }
}
