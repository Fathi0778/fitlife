import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../main_shell.dart';
import 'welcome_screen.dart';

/// Decides what to show based on the login state:
/// loading → checking session, no user → Welcome, user → main app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (!auth.isInitialised) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = auth.user;
    if (user == null) return const WelcomeScreen();

    // The key is the user's ID, so a different account always gets a
    // completely fresh MainShell and never sees the previous user's data.
    return MainShell(key: ValueKey(user.uid));
  }
}