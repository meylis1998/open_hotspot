import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

abstract class HotspotEvent extends Equatable {
  const HotspotEvent();

  @override
  List<Object?> get props => [];
}

class HotspotStartRequested extends HotspotEvent {
  final String ssid;
  final String password;
  final WifiBand band;
  final bool useFallback;

  const HotspotStartRequested({
    required this.ssid,
    required this.password,
    this.band = WifiBand.any,
    this.useFallback = false,
  });

  @override
  List<Object?> get props => [ssid, password, band, useFallback];
}

class HotspotStopRequested extends HotspotEvent {
  const HotspotStopRequested();
}

class HotspotConfigureRequested extends HotspotEvent {
  final String ssid;
  final String password;
  final WifiBand band;

  const HotspotConfigureRequested({
    required this.ssid,
    required this.password,
    this.band = WifiBand.any,
  });

  @override
  List<Object?> get props => [ssid, password, band];
}

class HotspotCheckCapabilityRequested extends HotspotEvent {
  const HotspotCheckCapabilityRequested();
}
