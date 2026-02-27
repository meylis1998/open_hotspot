import 'package:go_router/go_router.dart';

import 'package:open_hotspot/features/bandwidth/presentation/pages/bandwidth_page.dart';
import 'package:open_hotspot/features/clients/presentation/pages/clients_page.dart';
import 'package:open_hotspot/features/hotspot/presentation/pages/hotspot_page.dart';
import 'package:open_hotspot/features/settings/presentation/pages/settings_page.dart';
import 'package:open_hotspot/shared/widgets/app_shell.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/hotspot',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/hotspot',
            builder: (_, _) => const HotspotPage(),
          ),
          GoRoute(
            path: '/clients',
            builder: (_, _) => const ClientsPage(),
          ),
          GoRoute(
            path: '/bandwidth',
            builder: (_, _) => const BandwidthPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, _) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
}
