import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'views/main_shell.dart';

Future<void> main() async {
  // Needed before calling native code (Firebase) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to the FitLife Firebase project.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Keep a local copy of Firestore data on the phone, so records can be
  // viewed, added, edited and deleted offline and synced when back online.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const FitLifeApp());
}

/// Root widget of the FitLife application.
class FitLifeApp extends StatelessWidget {
  const FitLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}