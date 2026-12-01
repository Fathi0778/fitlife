import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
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

  // Global error handling: unexpected errors are logged instead of
  // crashing the app, and the release app never shows a red error screen.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FitLife UI error: ${details.exceptionAsString()}');
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    debugPrint('FitLife unexpected error: $error');
    return true;
  };
  ErrorWidget.builder = (details) => kReleaseMode
      ? const _FriendlyErrorWidget()
      : ErrorWidget(details.exception);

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

/// Shown in the release app instead of the red error screen if a part of a
/// screen fails to build.
class _FriendlyErrorWidget extends StatelessWidget {
  const _FriendlyErrorWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Something went wrong showing this part of the screen.',
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
        ),
      ),
    );
  }
}