import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:open_hotspot/core/dependency_injection/injection_container.dart';
import 'package:open_hotspot/core/navigation/app_router.dart';
import 'package:open_hotspot/core/theme/app_theme.dart';
import 'package:open_hotspot/features/bandwidth/presentation/bloc/bandwidth_bloc.dart';
import 'package:open_hotspot/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:open_hotspot/features/hotspot/presentation/bloc/hotspot_bloc.dart';
import 'package:open_hotspot/features/settings/presentation/bloc/settings_bloc.dart';

class OpenHotspotApp extends StatelessWidget {
  const OpenHotspotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<HotspotBloc>()..add(const HotspotCheckCapabilityRequested()),
        ),
        BlocProvider(create: (_) => sl<ClientsBloc>()),
        BlocProvider(create: (_) => sl<BandwidthBloc>()),
        BlocProvider(
          create: (_) => sl<SettingsBloc>()..add(const SettingsLoaded()),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsBlocState>(
        buildWhen: (prev, curr) => prev.themeMode != curr.themeMode,
        builder: (context, settingsState) {
          return MaterialApp.router(
            title: 'OpenHotspot',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: AppTheme.getThemeMode(settingsState.themeMode),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
