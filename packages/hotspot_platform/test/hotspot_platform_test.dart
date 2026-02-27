import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:hotspot_platform/hotspot_platform_platform_interface.dart';
import 'package:hotspot_platform/hotspot_platform_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockHotspotPlatformPlatform
    with MockPlatformInterfaceMixin
    implements HotspotPlatformPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final HotspotPlatformPlatform initialPlatform = HotspotPlatformPlatform.instance;

  test('$MethodChannelHotspotPlatform is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelHotspotPlatform>());
  });

  test('getPlatformVersion', () async {
    HotspotPlatform hotspotPlatformPlugin = HotspotPlatform();
    MockHotspotPlatformPlatform fakePlatform = MockHotspotPlatformPlatform();
    HotspotPlatformPlatform.instance = fakePlatform;

    expect(await hotspotPlatformPlugin.getPlatformVersion(), '42');
  });
}
