import 'package:material_ui/material_ui.dart';
import '../views/auth/forgot_password_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/goals/goals_screen.dart';
import '../views/settings/settings_screen.dart';

/// Named routes used for navigation between screens.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String goals = '/goals';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        goals: (_) => const GoalsScreen(),
        settings: (_) => const SettingsScreen(),
      };
}