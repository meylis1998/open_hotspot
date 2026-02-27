import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:open_hotspot/features/hotspot/presentation/bloc/hotspot_bloc.dart';
import 'package:open_hotspot/features/settings/presentation/bloc/settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsBlocState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'General',
              children: [
                SwitchListTile(
                  title: const Text('Auto-start hotspot on launch'),
                  subtitle: const Text(
                    'Automatically start the hotspot when the app opens',
                  ),
                  value: state.autoStartHotspot,
                  onChanged: (value) {
                    context
                        .read<SettingsBloc>()
                        .add(SettingsAutoStartChanged(value));
                  },
                ),
                SwitchListTile(
                  title: const Text('Minimize to system tray on close'),
                  subtitle: const Text(
                    'Keep the app running in the system tray when closed',
                  ),
                  value: state.minimizeToTray,
                  onChanged: (value) {
                    context
                        .read<SettingsBloc>()
                        .add(SettingsMinimizeToTrayChanged(value));
                  },
                ),
                SwitchListTile(
                  title: const Text('Start with Windows'),
                  subtitle: const Text(
                    'Launch OpenHotspot automatically when Windows starts',
                  ),
                  value: state.startWithWindows,
                  onChanged: (value) {
                    context
                        .read<SettingsBloc>()
                        .add(SettingsStartWithWindowsChanged(value));
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Appearance',
              children: [
                ListTile(
                  title: const Text('Theme'),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'system', label: Text('System')),
                      ButtonSegment(value: 'light', label: Text('Light')),
                      ButtonSegment(value: 'dark', label: Text('Dark')),
                    ],
                    selected: {state.themeMode},
                    onSelectionChanged: (selection) {
                      context
                          .read<SettingsBloc>()
                          .add(SettingsThemeModeChanged(selection.first));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Info',
              children: [
                BlocBuilder<HotspotBloc, HotspotBlocState>(
                  buildWhen: (prev, curr) =>
                      prev.hasModernApi != curr.hasModernApi,
                  builder: (context, hotspotState) {
                    return ListTile(
                      title: const Text('API Mode'),
                      subtitle: Text(
                        hotspotState.hasModernApi
                            ? 'Modern WinRT API'
                            : 'Legacy netsh',
                      ),
                      leading: Icon(
                        hotspotState.hasModernApi
                            ? Icons.new_releases
                            : Icons.history,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
