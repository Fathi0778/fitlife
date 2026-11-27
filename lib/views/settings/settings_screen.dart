import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/connectivity_viewmodel.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../../widgets/delete_account_dialog.dart';
import '../../widgets/logout_button.dart';
import '../../widgets/section_title.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAccount(BuildContext context, bool isOnline) async {
    final messenger = ScaffoldMessenger.of(context);

    if (!isOnline) {
      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('You need an internet connection to delete your account.'),
        ),
      );
      return;
    }

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DeleteAccountDialog(),
    );

    if (deleted == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Your account has been deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeViewModel = context.watch<ThemeViewModel>();
    final isOnline = context.watch<ConnectivityViewModel>().isOnline;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.phone_android),
                        ),
                      ],
                      selected: {themeViewModel.themeMode},
                      onSelectionChanged: (selection) =>
                          themeViewModel.setThemeMode(selection.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Connection'),
          Card(
            child: ListTile(
              leading: Icon(
                isOnline ? Icons.wifi : Icons.wifi_off,
                color: isOnline ? AppColors.primary : AppColors.calories,
              ),
              title: Text(isOnline ? 'Online' : 'Offline'),
              subtitle: Text(
                isOnline
                    ? 'Your changes sync to the cloud automatically.'
                    : 'Your changes are saved on this device and will sync '
                        'when you reconnect.',
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle('About'),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('FitLife'),
                  subtitle:
                      Text('Smart Health & Fitness Tracker · Version 1.0.0'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.health_and_safety_outlined),
                  title: Text('Health disclaimer'),
                  subtitle: Text(
                    'FitLife helps you track habits and goals. It does not '
                    'provide medical diagnoses or replace professional '
                    'medical advice.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const LogoutButton(),
          const SizedBox(height: 28),
          const SectionTitle('Danger zone'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined,
                  color: AppColors.error),
              title: const Text(
                'Delete account',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle:
                  const Text('Permanently remove your account and all your data'),
              onTap: () => _deleteAccount(context, isOnline),
            ),
          ),
        ],
      ),
    );
  }
}