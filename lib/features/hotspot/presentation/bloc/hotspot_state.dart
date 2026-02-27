import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

enum HotspotStatus { initial, loading, running, stopped, error }

class HotspotBlocState extends Equatable {
  final HotspotStatus status;
  final String ssid;
  final String password;
  final WifiBand band;
  final int clientCount;
  final String? errorMessage;
  final bool hasModernApi;
  final bool hasWifiAdapter;
  final Duration uptime;

  const HotspotBlocState({
    this.status = HotspotStatus.initial,
    this.ssid = 'OpenHotspot',
    this.password = '12345678',
    this.band = WifiBand.any,
    this.clientCount = 0,
    this.errorMessage,
    this.hasModernApi = false,
    this.hasWifiAdapter = false,
    this.uptime = Duration.zero,
  });

  HotspotBlocState copyWith({
    HotspotStatus? status,
    String? ssid,
    String? password,
    WifiBand? band,
    int? clientCount,
    String? errorMessage,
    bool? hasModernApi,
    bool? hasWifiAdapter,
    Duration? uptime,
  }) {
    return HotspotBlocState(
      status: status ?? this.status,
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      band: band ?? this.band,
      clientCount: clientCount ?? this.clientCount,
      errorMessage: errorMessage,
      hasModernApi: hasModernApi ?? this.hasModernApi,
      hasWifiAdapter: hasWifiAdapter ?? this.hasWifiAdapter,
      uptime: uptime ?? this.uptime,
    );
  }

  @override
  List<Object?> get props => [
        status,
        ssid,
        password,
        band,
        clientCount,
        errorMessage,
        hasModernApi,
        hasWifiAdapter,
        uptime,
      ];
}
