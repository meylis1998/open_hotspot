import 'package:hotspot_platform/hotspot_platform.dart';

abstract class BandwidthRepository {
  Future<bool> startMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  });
  Future<bool> stopMonitoring();
  Stream<BandwidthInfo> get onBandwidthUpdate;
}
