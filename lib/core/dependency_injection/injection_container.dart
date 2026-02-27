import 'package:get_it/get_it.dart';
import 'package:hotspot_platform/hotspot_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/bandwidth/data/repositories/bandwidth_repository_impl.dart';
import '../../features/bandwidth/domain/repositories/bandwidth_repository.dart';
import '../../features/bandwidth/presentation/bloc/bandwidth_bloc.dart';
import '../../features/clients/data/repositories/clients_repository_impl.dart';
import '../../features/clients/domain/repositories/clients_repository.dart';
import '../../features/clients/presentation/bloc/clients_bloc.dart';
import '../../features/hotspot/data/repositories/hotspot_repository_impl.dart';
import '../../features/hotspot/domain/repositories/hotspot_repository.dart';
import '../../features/hotspot/presentation/bloc/hotspot_bloc.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/system_tray/system_tray_manager.dart';

final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // Services
  sl.registerLazySingleton<HotspotService>(() => HotspotService());

  // Repositories
  sl.registerLazySingleton<HotspotRepository>(
    () => HotspotRepositoryImpl(sl<HotspotService>()),
  );
  sl.registerLazySingleton<ClientsRepository>(
    () => ClientsRepositoryImpl(sl<HotspotService>()),
  );
  sl.registerLazySingleton<BandwidthRepository>(
    () => BandwidthRepositoryImpl(sl<HotspotService>()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl<SharedPreferences>()),
  );

  // BLoCs
  sl.registerFactory(() => HotspotBloc(sl<HotspotRepository>()));
  sl.registerFactory(() => ClientsBloc(sl<ClientsRepository>()));
  sl.registerFactory(() => BandwidthBloc(sl<BandwidthRepository>()));
  sl.registerFactory(() => SettingsBloc(sl<SettingsRepository>()));

  // System tray
  sl.registerLazySingleton(() => SystemTrayManager());
}
