import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:hotspot_platform/hotspot_platform_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelHotspotPlatform();
  const channel = MethodChannel('hotspot_platform');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      switch (methodCall.method) {
        case 'getPlatformVersion':
          return 'Windows 10+';
        case 'checkCapability':
          return {'hasModernApi': true, 'hasWifiAdapter': true};
        case 'configureHotspot':
          return true;
        case 'startHotspot':
          return {
            'isRunning': true,
            'clientCount': 0,
            'ssid': 'TestHotspot',
            'password': 'testpass',
            'band': 'any',
          };
        case 'stopHotspot':
          return true;
        case 'getConnectedClients':
          return [
            {
              'macAddress': 'AA:BB:CC:DD:EE:FF',
              'ipAddress': '192.168.137.2',
              'hostname': 'test-device',
            }
          ];
        case 'startBandwidthMonitoring':
          return true;
        case 'stopBandwidthMonitoring':
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), 'Windows 10+');
  });

  test('checkCapability', () async {
    final result = await platform.checkCapability();
    expect(result['hasModernApi'], true);
    expect(result['hasWifiAdapter'], true);
  });

  test('configureHotspot', () async {
    final result = await platform.configureHotspot(
      const HotspotConfig(ssid: 'Test', password: 'pass'),
    );
    expect(result, true);
  });

  test('startHotspot', () async {
    final result = await platform.startHotspot();
    expect(result.isRunning, true);
    expect(result.ssid, 'TestHotspot');
    expect(result.password, 'testpass');
    expect(result.clientCount, 0);
  });

  test('stopHotspot', () async {
    final result = await platform.stopHotspot();
    expect(result, true);
  });

  test('getConnectedClients', () async {
    final result = await platform.getConnectedClients();
    expect(result.length, 1);
    expect(result.first.macAddress, 'AA:BB:CC:DD:EE:FF');
    expect(result.first.ipAddress, '192.168.137.2');
    expect(result.first.hostname, 'test-device');
  });

  test('startBandwidthMonitoring', () async {
    final result = await platform.startBandwidthMonitoring(
      interfaceIndex: 1,
      intervalMs: 500,
    );
    expect(result, true);
  });

  test('stopBandwidthMonitoring', () async {
    final result = await platform.stopBandwidthMonitoring();
    expect(result, true);
  });
}
