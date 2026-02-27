import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

class ClientsBlocState extends Equatable {
  final List<ConnectedClient> clients;
  final bool isPolling;

  const ClientsBlocState({
    this.clients = const [],
    this.isPolling = false,
  });

  ClientsBlocState copyWith({
    List<ConnectedClient>? clients,
    bool? isPolling,
  }) {
    return ClientsBlocState(
      clients: clients ?? this.clients,
      isPolling: isPolling ?? this.isPolling,
    );
  }

  @override
  List<Object?> get props => [clients, isPolling];
}
