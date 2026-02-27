import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

abstract class BandwidthEvent extends Equatable {
  const BandwidthEvent();

  @override
  List<Object?> get props => [];
}

class BandwidthStartMonitoring extends BandwidthEvent {
  final int interfaceIndex;

  const BandwidthStartMonitoring({this.interfaceIndex = 0});

  @override
  List<Object?> get props => [interfaceIndex];
}

class BandwidthStopMonitoring extends BandwidthEvent {
  const BandwidthStopMonitoring();
}

class BandwidthDataReceived extends BandwidthEvent {
  final BandwidthInfo info;

  const BandwidthDataReceived(this.info);

  @override
  List<Object?> get props => [info];
}
