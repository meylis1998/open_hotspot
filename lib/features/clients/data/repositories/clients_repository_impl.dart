import 'package:hotspot_platform/hotspot_platform.dart';

import '../../domain/repositories/clients_repository.dart';

class ClientsRepositoryImpl implements ClientsRepository {
  final HotspotService _service;

  ClientsRepositoryImpl(this._service);

  @override
  Future<List<ConnectedClient>> getConnectedClients() {
    return _service.getConnectedClients();
  }

  @override
  Stream<List<ConnectedClient>> get onClientListChanged {
    return _service.onClientListChanged;
  }
}
