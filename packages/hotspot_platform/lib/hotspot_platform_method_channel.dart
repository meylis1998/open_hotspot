import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'hotspot_platform_platform_interface.dart';
import 'src/models/models.dart';

class MethodChannelHotspotPlatform extends HotspotPlatformInterface {
  @visibleForTesting
  final methodChannel = const MethodChannel('hotspot_platform');

  @visibleForTesting
  final bandwidthEventChannel =
      const EventChannel('hotspot_platform/bandwidth');

  @visibleForTesting
  final clientsEventChannel = const EventChannel('hotspot_platform/clients');

  Stream<BandwidthInfo>? _bandwidthStream;
  Stream<List<ConnectedClient>>? _clientsStream;

  @override
  Future<Map<String, bool>> checkCapability() async {
    final result =
        await methodChannel.invokeMapMethod<String, bool>('checkCapability');
    return result ?? {'hasModernApi': false, 'hasWifiAdapter': false};
  }

  @override
  Future<bool> configureHotspot(HotspotConfig config) async {
    final result = await methodChannel.invokeMethod<bool>(
      'configureHotspot',
      config.toMap(),
    );
    return result ?? false;
  }

  @override
  Future<HotspotState> startHotspot({bool useFallback = false}) async {
    final result = await methodChannel.invokeMapMethod<String, dynamic>(
      'startHotspot',
      {'useFallback': useFallback},
    );
    return HotspotState.fromMap(result ?? {});
  }

  @override
  Future<bool> stopHotspot() async {
    final result = await methodChannel.invokeMethod<bool>('stopHotspot');
    return result ?? false;
  }

  @override
  Future<List<ConnectedClient>> getConnectedClients() async {
    final result = await methodChannel.invokeListMethod<Map>(
      'getConnectedClients',
    );
    if (result == null) return [];
    return result
        .map((e) => ConnectedClient.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<bool> startBandwidthMonitoring({
    required int interfaceIndex,
    int intervalMs = 1000,
  }) async {
    final result = await methodChannel.invokeMethod<bool>(
      'startBandwidthMonitoring',
      {'interfaceIndex': interfaceIndex, 'intervalMs': intervalMs},
    );
    return result ?? false;
  }

  @override
  Future<bool> stopBandwidthMonitoring() async {
    final result = await methodChannel.invokeMethod<bool>(
      'stopBandwidthMonitoring',
    );
    return result ?? false;
  }

  @override
  Stream<BandwidthInfo> get onBandwidthUpdate {
    _bandwidthStream ??= bandwidthEventChannel
        .receiveBroadcastStream()
        .map((event) {
          final map = Map<String, dynamic>.from(event as Map);
          return BandwidthInfo.fromMap(map);
        });
    return _bandwidthStream!;
  }

  @override
  Stream<List<ConnectedClient>> get onClientListChanged {
    _clientsStream ??= clientsEventChannel
        .receiveBroadcastStream()
        .map((event) {
          final list = (event as List)
              .map((e) => ConnectedClient.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList();
          return list;
        });
    return _clientsStream!;
  }

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
