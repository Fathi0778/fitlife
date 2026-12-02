import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/activity_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/bmi_viewmodel.dart';
import '../viewmodels/sleep_viewmodel.dart';
import '../viewmodels/water_viewmodel.dart';
import '../viewmodels/weekly_report_viewmodel.dart';
import '../viewmodels/workout_viewmodel.dart';
import '../views/activity/activity_screen.dart';
import '../views/auth/forgot_password_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/bmi/bmi_screen.dart';
import '../views/goals/goals_screen.dart';
import '../views/insights/insights_screen.dart';
import '../views/report/weekly_report_screen.dart';
import '../views/settings/settings_screen.dart';
import '../views/sleep/sleep_screen.dart';
import '../views/water/water_screen.dart';
import '../views/workout/workout_screen.dart';

/// Named routes used for navigation between screens.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String goals = '/goals';
  static const String settings = '/settings';
  static const String activity = '/activity';
  static const String workout = '/workout';
  static const String water = '/water';
  static const String sleep = '/sleep';
  static const String bmi = '/bmi';
  static const String insights = '/insights';
  static const String weeklyReport = '/weekly-report';

  /// The logged-in user's ID (tracker screens are only reachable when logged in).
  static String _uid(BuildContext context) =>
      context.read<AuthViewModel>().user!.uid;

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        goals: (_) => const GoalsScreen(),
        settings: (_) => const SettingsScreen(),
        // Uses the InsightsViewModel provided by UserScope.
        insights: (_) => const InsightsScreen(),
        // Loads its data from the FitLife API backend service.
        weeklyReport: (context) => ChangeNotifierProvider(
              create: (_) => WeeklyReportViewModel(uid: _uid(context)),
              child: const WeeklyReportScreen(),
            ),
        // Each tracker gets its own ViewModel, created when the screen opens
        // and disposed when it closes.
        activity: (context) => ChangeNotifierProvider(
              create: (_) => ActivityViewModel(uid: _uid(context)),
              child: const ActivityScreen(),
            ),
        workout: (context) => ChangeNotifierProvider(
              create: (_) => WorkoutViewModel(uid: _uid(context)),
              child: const WorkoutScreen(),
            ),
        water: (context) => ChangeNotifierProvider(
              create: (_) => WaterViewModel(uid: _uid(context)),
              child: const WaterScreen(),
            ),
        sleep: (context) => ChangeNotifierProvider(
              create: (_) => SleepViewModel(uid: _uid(context)),
              child: const SleepScreen(),
            ),
        bmi: (context) => ChangeNotifierProvider(
              create: (_) => BmiViewModel(uid: _uid(context)),
              child: const BmiScreen(),
            ),
      };
}