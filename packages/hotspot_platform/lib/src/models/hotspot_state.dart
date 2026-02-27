import 'package:equatable/equatable.dart';

import 'wifi_band.dart';

class HotspotState extends Equatable {
  final bool isRunning;
  final int clientCount;
  final String ssid;
  final String password;
  final WifiBand band;

  const HotspotState({
    required this.isRunning,
    required this.clientCount,
    required this.ssid,
    required this.password,
    required this.band,
  });

  factory HotspotState.fromMap(Map<String, dynamic> map) {
    return HotspotState(
      isRunning: map['isRunning'] as bool? ?? false,
      clientCount: map['clientCount'] as int? ?? 0,
      ssid: map['ssid'] as String? ?? '',
      password: map['password'] as String? ?? '',
      band: WifiBand.values.byName(map['band'] as String? ?? 'any'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isRunning': isRunning,
      'clientCount': clientCount,
      'ssid': ssid,
      'password': password,
      'band': band.name,
    };
  }

  @override
  List<Object?> get props => [isRunning, clientCount, ssid, password, band];
}
