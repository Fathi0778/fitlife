import 'package:material_ui/material_ui.dart';
import '../../widgets/empty_state_widget.dart';

/// Profile tab. Account details are added in Phase 6.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const EmptyStateWidget(
        icon: Icons.person_outline,
        title: 'Profile',
        message: 'Your account, goals and settings will appear here.',
      ),
    );
  }
}