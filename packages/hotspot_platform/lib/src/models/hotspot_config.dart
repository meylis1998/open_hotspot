import 'package:equatable/equatable.dart';

import 'wifi_band.dart';

class HotspotConfig extends Equatable {
  final String ssid;
  final String password;
  final WifiBand band;

  const HotspotConfig({
    required this.ssid,
    required this.password,
    this.band = WifiBand.any,
  });

  factory HotspotConfig.fromMap(Map<String, dynamic> map) {
    return HotspotConfig(
      ssid: map['ssid'] as String,
      password: map['password'] as String,
      band: WifiBand.values.byName(map['band'] as String? ?? 'any'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ssid': ssid,
      'password': password,
      'band': band.name,
    };
  }

  @override
  List<Object?> get props => [ssid, password, band];
}
