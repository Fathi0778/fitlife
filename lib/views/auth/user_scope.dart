import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/goal_viewmodel.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../viewmodels/insights_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';

/// Creates ViewModels that belong to the logged-in user.
/// They are created at login and destroyed at logout. The ValueKey(uid)
/// means a different account always gets brand-new ViewModels, so one
/// user's data can never be shown to another user.
class UserScope extends StatelessWidget {
  const UserScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthViewModel, String?>((auth) => auth.user?.uid);
    if (uid == null) return child;

    return MultiProvider(
      key: ValueKey(uid),
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileViewModel(uid: uid)),
        ChangeNotifierProvider(create: (_) => GoalViewModel(uid: uid)),
        ChangeNotifierProvider(create: (_) => DashboardViewModel(uid: uid)),
        ChangeNotifierProvider(create: (_) => HistoryViewModel(uid: uid)),
        ChangeNotifierProvider(create: (_) => ProgressViewModel(uid: uid)),
        ChangeNotifierProvider(create: (_) => InsightsViewModel(uid: uid)),
      ],
      child: child,
    );
  }
}