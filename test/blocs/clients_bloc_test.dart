import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_hotspot/features/clients/domain/repositories/clients_repository.dart';
import 'package:open_hotspot/features/clients/presentation/bloc/clients_bloc.dart';

class MockClientsRepository extends Mock implements ClientsRepository {}

void main() {
  late MockClientsRepository mockRepository;
  late StreamController<List<ConnectedClient>> clientsController;

  setUp(() {
    mockRepository = MockClientsRepository();
    clientsController = StreamController<List<ConnectedClient>>.broadcast();
    when(() => mockRepository.onClientListChanged)
        .thenAnswer((_) => clientsController.stream);
  });

  tearDown(() {
    clientsController.close();
  });

  group('ClientsBloc', () {
    test('initial state is correct', () {
      final bloc = ClientsBloc(mockRepository);

      expect(bloc.state.clients, isEmpty);
      expect(bloc.state.isPolling, false);

      bloc.close();
    });

    blocTest<ClientsBloc, ClientsBlocState>(
      'starts polling and fetches initial clients',
      build: () {
        when(() => mockRepository.getConnectedClients())
            .thenAnswer((_) async => [
                  const ConnectedClient(
                    macAddress: 'AA:BB:CC:DD:EE:FF',
                    ipAddress: '192.168.137.2',
                    hostname: 'my-phone',
                  ),
                ]);
        return ClientsBloc(mockRepository);
      },
      act: (bloc) => bloc.add(const ClientsStartPolling()),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<ClientsBlocState>().having((s) => s.isPolling, 'isPolling', true),
        isA<ClientsBlocState>()
            .having((s) => s.clients.length, 'client count', 1)
            .having((s) => s.clients.first.hostname, 'hostname', 'my-phone'),
      ],
    );

    blocTest<ClientsBloc, ClientsBlocState>(
      'updates clients when ClientsUpdated received',
      build: () => ClientsBloc(mockRepository),
      act: (bloc) {
        bloc.add(const ClientsUpdated([
          ConnectedClient(
            macAddress: '11:22:33:44:55:66',
            ipAddress: '192.168.137.3',
            hostname: 'laptop',
          ),
        ]));
      },
      expect: () => [
        isA<ClientsBlocState>()
            .having((s) => s.clients.length, 'client count', 1)
            .having((s) => s.clients.first.hostname, 'hostname', 'laptop'),
      ],
    );

    blocTest<ClientsBloc, ClientsBlocState>(
      'stops polling and clears clients',
      build: () => ClientsBloc(mockRepository),
      seed: () => const ClientsBlocState(
        isPolling: true,
        clients: [
          ConnectedClient(
            macAddress: 'AA:BB:CC:DD:EE:FF',
            ipAddress: '192.168.137.2',
            hostname: 'device',
          ),
        ],
      ),
      act: (bloc) => bloc.add(const ClientsStopPolling()),
      expect: () => [
        isA<ClientsBlocState>()
            .having((s) => s.isPolling, 'isPolling', false)
            .having((s) => s.clients, 'clients', isEmpty),
      ],
    );

    blocTest<ClientsBloc, ClientsBlocState>(
      'ignores start when already polling',
      build: () => ClientsBloc(mockRepository),
      seed: () => const ClientsBlocState(isPolling: true),
      act: (bloc) => bloc.add(const ClientsStartPolling()),
      expect: () => [],
    );
  });
}
