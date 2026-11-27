import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/empty_state_widget.dart';

/// Home tab. Health summaries are added in Phase 7.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateFormat('EEEE, d MMMM').format(DateTime.now());
    final firstName = context.watch<AuthViewModel>().firstName;
    final greeting = firstName.isEmpty ? 'Hello 👋' : 'Hello, $firstName 👋';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              today,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 4),
            Text(
              greeting,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 40),
            const EmptyStateWidget(
              icon: Icons.favorite_outline,
              title: 'Your dashboard is on its way',
              message:
                  'Your daily health score, summaries and smart insights will appear here.',
            ),
          ],
        ),
      ),
    );
  }
}