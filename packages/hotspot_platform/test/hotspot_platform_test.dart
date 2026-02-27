import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:hotspot_platform/hotspot_platform_platform_interface.dart';
import 'package:hotspot_platform/hotspot_platform_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockHotspotPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements HotspotPlatformInterface {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<Map<String, bool>> checkCapability() =>
      Future.value({'hasModernApi': true, 'hasWifiAdapter': true});

  @override
  Future<bool> configureHotspot(HotspotConfig config) => Future.value(true);

  @override
  Future<HotspotState> startHotspot({bool useFallback = false}) =>
      Future.value(const HotspotState(
        isRunning: true,
        clientCount: 0,
        ssid: 'Test',
        password: 'pass',
        band: WifiBand.any,
      ));

  @override
  Future<bool> stopHotspot() => Future.value(true);

  @override
  Future<List<ConnectedClient>> getConnectedClients() => Future.value([]);

  @override
  Future<bool> startBandwidthMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  }) =>
      Future.value(true);

  @override
  Future<bool> stopBandwidthMonitoring() => Future.value(true);

  @override
  Stream<BandwidthInfo> get onBandwidthUpdate => const Stream.empty();

  @override
  Stream<List<ConnectedClient>> get onClientListChanged => const Stream.empty();
}

void main() {
  final HotspotPlatformInterface initialPlatform =
      HotspotPlatformInterface.instance;

  test('$MethodChannelHotspotPlatform is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelHotspotPlatform>());
  });

  test('getPlatformVersion', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    expect(await service.getPlatformVersion(), '42');
  });

  test('checkCapability', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    final result = await service.checkCapability();
    expect(result['hasModernApi'], true);
    expect(result['hasWifiAdapter'], true);
  });

  test('configureHotspot', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    final result = await service.configureHotspot(
      const HotspotConfig(ssid: 'Test', password: 'pass'),
    );
    expect(result, true);
  });

  test('startHotspot', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    final result = await service.startHotspot();
    expect(result.isRunning, true);
    expect(result.ssid, 'Test');
  });

  test('stopHotspot', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    final result = await service.stopHotspot();
    expect(result, true);
  });

  test('getConnectedClients', () async {
    final service = HotspotService();
    final fakePlatform = MockHotspotPlatform();
    HotspotPlatformInterface.instance = fakePlatform;

    final result = await service.getConnectedClients();
    expect(result, isEmpty);
  });

  group('platform interface methods throw UnimplementedError by default', () {
    // Reset to real platform to test default throws
    late HotspotPlatformInterface savedInstance;

    setUp(() {
      savedInstance = HotspotPlatformInterface.instance;
    });

    tearDown(() {
      HotspotPlatformInterface.instance = savedInstance;
    });

    test('checkCapability throws', () {
      // Create a minimal concrete subclass that doesn't override methods
      expect(
        () => _MinimalPlatform().checkCapability(),
        throwsUnimplementedError,
      );
    });

    test('configureHotspot throws', () {
      expect(
        () => _MinimalPlatform().configureHotspot(
          const HotspotConfig(ssid: 'a', password: 'b'),
        ),
        throwsUnimplementedError,
      );
    });

    test('startHotspot throws', () {
      expect(
        () => _MinimalPlatform().startHotspot(),
        throwsUnimplementedError,
      );
    });

    test('stopHotspot throws', () {
      expect(
        () => _MinimalPlatform().stopHotspot(),
        throwsUnimplementedError,
      );
    });

    test('getConnectedClients throws', () {
      expect(
        () => _MinimalPlatform().getConnectedClients(),
        throwsUnimplementedError,
      );
    });

    test('startBandwidthMonitoring throws', () {
      expect(
        () => _MinimalPlatform().startBandwidthMonitoring(interfaceIndex: 0),
        throwsUnimplementedError,
      );
    });

    test('stopBandwidthMonitoring throws', () {
      expect(
        () => _MinimalPlatform().stopBandwidthMonitoring(),
        throwsUnimplementedError,
      );
    });

    test('onBandwidthUpdate throws', () {
      expect(
        () => _MinimalPlatform().onBandwidthUpdate,
        throwsUnimplementedError,
      );
    });

    test('onClientListChanged throws', () {
      expect(
        () => _MinimalPlatform().onClientListChanged,
        throwsUnimplementedError,
      );
    });

    test('getPlatformVersion throws', () {
      expect(
        () => _MinimalPlatform().getPlatformVersion(),
        throwsUnimplementedError,
      );
    });
  });
}

/// A minimal implementation that doesn't override any methods,
/// used to verify the default UnimplementedError behavior.
class _MinimalPlatform extends HotspotPlatformInterface {}
