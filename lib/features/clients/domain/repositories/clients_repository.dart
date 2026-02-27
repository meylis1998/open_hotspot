import 'package:hotspot_platform/hotspot_platform.dart';

abstract class ClientsRepository {
  Future<List<ConnectedClient>> getConnectedClients();
  Stream<List<ConnectedClient>> get onClientListChanged;
}
