import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'views/main_shell.dart';

void main() {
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