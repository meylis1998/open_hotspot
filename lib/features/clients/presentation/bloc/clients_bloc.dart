import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/clients_repository.dart';
import 'clients_event.dart';
import 'clients_state.dart';

export 'clients_event.dart';
export 'clients_state.dart';

class ClientsBloc extends Bloc<ClientsEvent, ClientsBlocState> {
  final ClientsRepository _repository;
  Timer? _pollTimer;
  StreamSubscription? _clientStreamSubscription;

  ClientsBloc(this._repository) : super(const ClientsBlocState()) {
    on<ClientsStartPolling>(_onStartPolling);
    on<ClientsStopPolling>(_onStopPolling);
    on<ClientsUpdated>(_onClientsUpdated);
  }

  Future<void> _onStartPolling(
    ClientsStartPolling event,
    Emitter<ClientsBlocState> emit,
  ) async {
    if (state.isPolling) return;

    emit(state.copyWith(isPolling: true));

    // Initial fetch
    try {
      final clients = await _repository.getConnectedClients();
      add(ClientsUpdated(clients));
    } catch (_) {}

    // Periodic polling
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final clients = await _repository.getConnectedClients();
        add(ClientsUpdated(clients));
      } catch (_) {}
    });

    // Also listen to native event stream
    _clientStreamSubscription = _repository.onClientListChanged.listen(
      (clients) => add(ClientsUpdated(clients)),
    );
  }

  void _onStopPolling(
    ClientsStopPolling event,
    Emitter<ClientsBlocState> emit,
  ) {
    _cancelSubscriptions();
    emit(state.copyWith(isPolling: false, clients: const []));
  }

  void _onClientsUpdated(
    ClientsUpdated event,
    Emitter<ClientsBlocState> emit,
  ) {
    emit(state.copyWith(clients: event.clients));
  }

  void _cancelSubscriptions() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _clientStreamSubscription?.cancel();
    _clientStreamSubscription = null;
  }

  @override
  Future<void> close() {
    _cancelSubscriptions();
    return super.close();
  }
}
