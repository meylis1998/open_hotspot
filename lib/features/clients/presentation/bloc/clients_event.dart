import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

abstract class ClientsEvent extends Equatable {
  const ClientsEvent();

  @override
  List<Object?> get props => [];
}

class ClientsStartPolling extends ClientsEvent {
  const ClientsStartPolling();
}

class ClientsStopPolling extends ClientsEvent {
  const ClientsStopPolling();
}

class ClientsUpdated extends ClientsEvent {
  final List<ConnectedClient> clients;

  const ClientsUpdated(this.clients);

  @override
  List<Object?> get props => [clients];
}
