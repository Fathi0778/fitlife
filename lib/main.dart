import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'routes/app_routes.dart';
import 'services/sync_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/connectivity_viewmodel.dart';
import 'viewmodels/sync_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/auth/auth_gate.dart';
import 'views/auth/user_scope.dart';

Future<void> main() async {
  // Needed before calling native code (Firebase) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to the FitLife Firebase project.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Keep a local copy of Firestore data on the phone so records work offline
  // and sync automatically when the connection returns.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Changes saved offline in an earlier session are still queued by
  // Firestore. Count them as pending until the server confirms them.
  SyncService.instance.track(FirebaseFirestore.instance.waitForPendingWrites());

  // Load the saved theme first so the app opens in the right colours.
  final themeViewModel = ThemeViewModel();
  await themeViewModel.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider.value(value: themeViewModel),
        ChangeNotifierProvider(create: (_) => ConnectivityViewModel()),
        ChangeNotifierProvider(create: (_) => SyncViewModel()),
      ],
      child: const FitLifeApp(),
    ),
  );
}

/// Root widget of the FitLife application.
class FitLifeApp extends StatelessWidget {
  const FitLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeViewModel>().themeMode;

    return MaterialApp(
      title: 'FitLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const AuthGate(),
      routes: AppRoutes.routes,
      // Wraps every screen so user-specific ViewModels are available
      // everywhere while a user is logged in.
      builder: (context, child) =>
          UserScope(child: child ?? const SizedBox.shrink()),
    );
  }
}