import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

void main() {
  group('HotspotConfig', () {
    test('toMap/fromMap round-trip', () {
      const config = HotspotConfig(
        ssid: 'TestNetwork',
        password: 'pass1234',
        band: WifiBand.band5ghz,
      );

      final map = config.toMap();
      final restored = HotspotConfig.fromMap(map);

      expect(restored, equals(config));
      expect(map['ssid'], 'TestNetwork');
      expect(map['password'], 'pass1234');
      expect(map['band'], 'band5ghz');
    });

    test('fromMap with defaults', () {
      final config = HotspotConfig.fromMap({
        'ssid': 'Net',
        'password': 'pw',
      });

      expect(config.ssid, 'Net');
      expect(config.password, 'pw');
      expect(config.band, WifiBand.any);
    });

    test('equality', () {
      const a = HotspotConfig(ssid: 'A', password: 'B');
      const b = HotspotConfig(ssid: 'A', password: 'B');
      const c = HotspotConfig(ssid: 'C', password: 'B');

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });

  group('HotspotState', () {
    test('toMap/fromMap round-trip', () {
      const state = HotspotState(
        isRunning: true,
        clientCount: 3,
        ssid: 'MyHotspot',
        password: 'secret',
        band: WifiBand.band2_4ghz,
      );

      final map = state.toMap();
      final restored = HotspotState.fromMap(map);

      expect(restored, equals(state));
    });

    test('fromMap with missing fields uses defaults', () {
      final state = HotspotState.fromMap({});

      expect(state.isRunning, false);
      expect(state.clientCount, 0);
      expect(state.ssid, '');
      expect(state.password, '');
      expect(state.band, WifiBand.any);
    });
  });

  group('ConnectedClient', () {
    test('toMap/fromMap round-trip', () {
      const client = ConnectedClient(
        macAddress: 'AA:BB:CC:DD:EE:FF',
        ipAddress: '192.168.137.2',
        hostname: 'my-phone',
      );

      final map = client.toMap();
      final restored = ConnectedClient.fromMap(map);

      expect(restored, equals(client));
      expect(map['macAddress'], 'AA:BB:CC:DD:EE:FF');
    });

    test('fromMap with missing fields uses empty strings', () {
      final client = ConnectedClient.fromMap({});

      expect(client.macAddress, '');
      expect(client.ipAddress, '');
      expect(client.hostname, '');
    });
  });

  group('BandwidthInfo', () {
    test('toMap/fromMap round-trip', () {
      const info = BandwidthInfo(
        uploadRate: 1024.5,
        downloadRate: 2048.75,
        totalUpload: 1048576,
        totalDownload: 2097152,
      );

      final map = info.toMap();
      final restored = BandwidthInfo.fromMap(map);

      expect(restored, equals(info));
    });

    test('fromMap with int values converts to double', () {
      final info = BandwidthInfo.fromMap({
        'uploadRate': 100,
        'downloadRate': 200,
        'totalUpload': 300,
        'totalDownload': 400,
      });

      expect(info.uploadRate, 100.0);
      expect(info.downloadRate, 200.0);
    });

    test('fromMap with missing fields uses zero defaults', () {
      final info = BandwidthInfo.fromMap({});

      expect(info.uploadRate, 0.0);
      expect(info.downloadRate, 0.0);
      expect(info.totalUpload, 0);
      expect(info.totalDownload, 0);
    });
  });

  group('WifiBand', () {
    test('has expected values', () {
      expect(WifiBand.values.length, 3);
      expect(WifiBand.values, contains(WifiBand.band2_4ghz));
      expect(WifiBand.values, contains(WifiBand.band5ghz));
      expect(WifiBand.values, contains(WifiBand.any));
    });
  });

  group('HotspotError', () {
    test('has expected values', () {
      expect(HotspotError.values, contains(HotspotError.unknown));
      expect(HotspotError.values, contains(HotspotError.notSupported));
      expect(HotspotError.values, contains(HotspotError.noWifiAdapter));
      expect(HotspotError.values, contains(HotspotError.startFailed));
      expect(HotspotError.values, contains(HotspotError.accessDenied));
    });
  });

  group('TetheringCapability', () {
    test('has expected values', () {
      expect(TetheringCapability.values.length, 3);
      expect(TetheringCapability.values, contains(TetheringCapability.supported));
      expect(TetheringCapability.values, contains(TetheringCapability.notSupported));
    });
  });
}
