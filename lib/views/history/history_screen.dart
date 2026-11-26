import 'package:material_ui/material_ui.dart';
import '../../widgets/empty_state_widget.dart';

/// History tab. Search and filtering are added in Phase 13.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: const EmptyStateWidget(
        icon: Icons.history,
        title: 'No records yet',
        message: 'Your saved health records will appear here.',
      ),
    );
  }
}