import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_colors.dart';
import 'core/services/connectivity_service.dart';
import 'features/access/data/repositories/device_access_repository.dart';
import 'features/access/presentation/bloc/access_bloc.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/rooms/data/repositories/room_repository.dart';
import 'features/rooms/presentation/bloc/room_bloc.dart';
import 'features/rooms/presentation/bloc/room_event.dart';
import 'features/tenants/data/repositories/tenant_repository.dart';
import 'features/tenants/presentation/bloc/tenant_bloc.dart';
import 'features/tenants/presentation/bloc/tenant_event.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable offline caching & unlimited cache size for offline usage
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } else {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  }

  // Initialize network monitoring for offline awareness
  ConnectivityService().initialize();

  final authRepository = AuthRepository();
  final roomRepository = RoomRepository();
  final tenantRepository = TenantRepository();
  final accessRepository = DeviceAccessRepository();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: roomRepository),
        RepositoryProvider.value(value: tenantRepository),
        RepositoryProvider.value(value: accessRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(authRepository: authRepository)..add(CheckAuthStatus()),
          ),
          BlocProvider<AccessBloc>(
            create: (_) => AccessBloc(repository: accessRepository),
          ),
          BlocProvider<RoomBloc>(
            create: (_) => RoomBloc(roomRepository: roomRepository)..add(LoadRooms()),
          ),
          BlocProvider<TenantBloc>(
            create: (_) => TenantBloc(tenantRepository: tenantRepository)..add(LoadTenants()),
          ),
        ],
        child: const LodgeManagerApp(),
      ),
    ),
  );
}

class LodgeManagerApp extends StatelessWidget {
  const LodgeManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoomP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.success,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
