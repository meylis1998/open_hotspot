import 'package:hotspot_platform/hotspot_platform.dart';

abstract class HotspotRepository {
  Future<Map<String, bool>> checkCapability();
  Future<bool> configureHotspot({
    required String ssid,
    required String password,
    required WifiBand band,
  });
  Future<HotspotState> startHotspot({bool useFallback = false});
  Future<bool> stopHotspot();
}
