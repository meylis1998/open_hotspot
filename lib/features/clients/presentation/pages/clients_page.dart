import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:open_hotspot/features/clients/presentation/bloc/clients_bloc.dart';

class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientsBloc, ClientsBlocState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Connected Devices',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(width: 12),
                  Badge(
                    label: Text('${state.clients.length}'),
                    child: const Icon(Icons.devices),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: state.clients.isEmpty
                    ? _buildEmptyState(context)
                    : _buildClientList(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.devices_other,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No devices connected',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientList(BuildContext context, ClientsBlocState state) {
    return ListView.separated(
      itemCount: state.clients.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final client = state.clients[index];
        final hostnameLower = client.hostname.toLowerCase();
        final isPhone = hostnameLower.contains('phone') ||
            hostnameLower.contains('android') ||
            hostnameLower.contains('iphone') ||
            hostnameLower.contains('ipad');

        return ListTile(
          leading: Icon(
            isPhone ? Icons.phone_android : Icons.laptop_mac,
            size: 32,
          ),
          title: Text(
            client.hostname.isNotEmpty ? client.hostname : 'Unknown Device',
          ),
          subtitle: Text(client.ipAddress),
          trailing: Text(
            client.macAddress,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
    );
  }
}
