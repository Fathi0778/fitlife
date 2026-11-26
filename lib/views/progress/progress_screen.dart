import 'package:material_ui/material_ui.dart';
import '../../widgets/empty_state_widget.dart';

/// Progress tab. Charts are added in Phase 14.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: const EmptyStateWidget(
        icon: Icons.bar_chart,
        title: 'No progress data yet',
        message: 'Charts of your weekly and monthly progress will appear here.',
      ),
    );
  }
}