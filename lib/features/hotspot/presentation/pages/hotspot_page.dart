import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

import 'package:open_hotspot/core/utils/format_utils.dart';
import 'package:open_hotspot/features/bandwidth/presentation/bloc/bandwidth_bloc.dart';
import 'package:open_hotspot/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:open_hotspot/features/hotspot/presentation/bloc/hotspot_bloc.dart';
import 'package:open_hotspot/features/hotspot/presentation/widgets/start_stop_button.dart';
import 'package:open_hotspot/shared/widgets/stat_card.dart';

class HotspotPage extends StatefulWidget {
  const HotspotPage({super.key});

  @override
  State<HotspotPage> createState() => _HotspotPageState();
}

class _HotspotPageState extends State<HotspotPage> {
  late final TextEditingController _ssidController;
  late final TextEditingController _passwordController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final hotspotState = context.read<HotspotBloc>().state;
    _ssidController = TextEditingController(text: hotspotState.ssid);
    _passwordController = TextEditingController(text: hotspotState.password);
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HotspotBloc, HotspotBlocState>(
      listener: (context, state) {
        if (state.status == HotspotStatus.running) {
          context.read<ClientsBloc>().add(const ClientsStartPolling());
          context.read<BandwidthBloc>().add(const BandwidthStartMonitoring());
        } else if (state.status == HotspotStatus.stopped) {
          context.read<ClientsBloc>().add(const ClientsStopPolling());
          context.read<BandwidthBloc>().add(const BandwidthStopMonitoring());
        } else if (state.status == HotspotStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildStartStopSection(),
            const SizedBox(height: 32),
            _buildConfigSection(),
            const SizedBox(height: 24),
            _buildStatsRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildStartStopSection() {
    return BlocBuilder<HotspotBloc, HotspotBlocState>(
      buildWhen: (prev, curr) => prev.status != curr.status,
      builder: (context, state) {
        final isRunning = state.status == HotspotStatus.running;
        final isLoading = state.status == HotspotStatus.loading;

        return Center(
          child: StartStopButton(
            isRunning: isRunning,
            isLoading: isLoading,
            onPressed: () {
              if (isRunning) {
                context
                    .read<HotspotBloc>()
                    .add(const HotspotStopRequested());
              } else {
                context.read<HotspotBloc>().add(
                      HotspotStartRequested(
                        ssid: _ssidController.text,
                        password: _passwordController.text,
                        band: context.read<HotspotBloc>().state.band,
                      ),
                    );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildConfigSection() {
    return BlocBuilder<HotspotBloc, HotspotBlocState>(
      buildWhen: (prev, curr) =>
          prev.band != curr.band || prev.status != curr.status,
      builder: (context, state) {
        final enabled = state.status != HotspotStatus.running &&
            state.status != HotspotStatus.loading;

        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ssidController,
                enabled: enabled,
                decoration: const InputDecoration(
                  labelText: 'SSID',
                  prefixIcon: Icon(Icons.wifi),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _passwordController,
                enabled: enabled,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        tooltip: 'Copy password',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: _passwordController.text),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Password copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<WifiBand>(
                initialValue: state.band,
                decoration: const InputDecoration(
                  labelText: 'Band',
                  prefixIcon: Icon(Icons.signal_wifi_4_bar),
                ),
                items: const [
                  DropdownMenuItem(
                    value: WifiBand.any,
                    child: Text('Any'),
                  ),
                  DropdownMenuItem(
                    value: WifiBand.band2_4ghz,
                    child: Text('2.4 GHz'),
                  ),
                  DropdownMenuItem(
                    value: WifiBand.band5ghz,
                    child: Text('5 GHz'),
                  ),
                ],
                onChanged: enabled
                    ? (band) {
                        if (band != null) {
                          context
                              .read<HotspotBloc>()
                              .add(HotspotConfigureRequested(
                                ssid: _ssidController.text,
                                password: _passwordController.text,
                                band: band,
                              ));
                        }
                      }
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: BlocBuilder<HotspotBloc, HotspotBlocState>(
            buildWhen: (prev, curr) => prev.clientCount != curr.clientCount,
            builder: (context, state) {
              return StatCard(
                icon: Icons.devices,
                label: 'Clients',
                value: '${state.clientCount}',
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<HotspotBloc, HotspotBlocState>(
            buildWhen: (prev, curr) => prev.uptime != curr.uptime,
            builder: (context, state) {
              return StatCard(
                icon: Icons.timer,
                label: 'Uptime',
                value: formatDuration(state.uptime),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<BandwidthBloc, BandwidthBlocState>(
            buildWhen: (prev, curr) =>
                prev.currentInfo?.uploadRate != curr.currentInfo?.uploadRate,
            builder: (context, state) {
              return StatCard(
                icon: Icons.upload,
                label: 'Upload',
                value: formatBandwidth(state.currentInfo?.uploadRate ?? 0),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<BandwidthBloc, BandwidthBlocState>(
            buildWhen: (prev, curr) =>
                prev.currentInfo?.downloadRate !=
                curr.currentInfo?.downloadRate,
            builder: (context, state) {
              return StatCard(
                icon: Icons.download,
                label: 'Download',
                value: formatBandwidth(state.currentInfo?.downloadRate ?? 0),
              );
            },
          ),
        ),
      ],
    );
  }
}
