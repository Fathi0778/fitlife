import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/bmi_model.dart';
import '../../viewmodels/bmi_viewmodel.dart';
import '../../widgets/bmi_scale_indicator.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_badge.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/section_title.dart';
import 'bmi_form_screen.dart';
import 'bmi_widgets.dart';

/// BMI: latest result with the custom scale, plus history.
class BmiScreen extends StatelessWidget {
  const BmiScreen({super.key});

  void _openForm(BuildContext context, {BmiModel? existing}) {
    final viewModel = context.read<BmiViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: viewModel,
          child: BmiFormScreen(existing: existing),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, BmiModel record) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete BMI record?',
      message: 'This will delete your BMI record from '
          '${DateFormat('d MMMM yyyy').format(record.measuredAt)}.',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<BmiViewModel>();
    viewModel.delete(record);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('BMI record deleted'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => viewModel.restore(record),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BmiViewModel>();
    final latest = viewModel.latest;
    final records = viewModel.records;

    return Scaffold(
      appBar: AppBar(title: const Text('BMI')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Calculate'),
      ),
      body: !viewModel.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                if (latest == null)
                  Card(
                    child: Column(
                      children: [
                        const EmptyStateWidget(
                          icon: Icons.monitor_weight_outlined,
                          title: 'No BMI calculated yet',
                          message:
                              'Enter your height and weight to calculate your BMI.',
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: ElevatedButton(
                            onPressed: () => _openForm(context),
                            child: const Text('Calculate BMI'),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _LatestCard(record: latest, change: viewModel.change),
                const SizedBox(height: 16),
                const InfoBanner(message: bmiDisclaimer),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    viewModel.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 24),
                const SectionTitle('History'),
                if (records.isEmpty)
                  const Card(
                    child: EmptyStateWidget(
                      icon: Icons.history,
                      title: 'No history yet',
                      message: 'Your saved BMI results will appear here.',
                    ),
                  )
                else
                  for (final record in records)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BmiTile(
                        record: record,
                        onEdit: () => _openForm(context, existing: record),
                        onDelete: () => _delete(context, record),
                      ),
                    ),
              ],
            ),
    );
  }
}

class _LatestCard extends StatelessWidget {
  const _LatestCard({required this.record, required this.change});

  final BmiModel record;
  final double? change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final difference = change;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Latest result',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  DateFormat('d MMM yyyy').format(record.measuredAt),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  record.bmi.toStringAsFixed(1),
                  style: theme.textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BmiCategoryBadge(category: record.category),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${_trim(record.heightCm)} cm · ${_trim(record.weightKg)} kg'
              '${difference == null ? '' : ' · ${_changeText(difference)}'}',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 16),
            BmiScaleIndicator(bmi: record.bmi),
          ],
        ),
      ),
    );
  }

  static String _changeText(double difference) {
    if (difference == 0) return 'no change since last time';
    final arrow = difference > 0 ? '↑' : '↓';
    return '$arrow ${difference.abs().toStringAsFixed(1)} since last time';
  }
}

/// 170.0 → "170", 70.5 → "70.5"
String _trim(double value) =>
    value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

class _BmiTile extends StatelessWidget {
  const _BmiTile({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final BmiModel record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            children: [
              DateBadge(date: record.measuredAt, color: AppColors.secondary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'BMI ${record.bmi.toStringAsFixed(1)}',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: BmiCategoryBadge(category: record.category),
                        ),
                        const Spacer(),
                        if (record.isPending)
                          Tooltip(
                            message: 'Saved on this device, waiting to sync',
                            child: Icon(Icons.cloud_upload_outlined,
                                size: 18, color: muted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_trim(record.heightCm)} cm · '
                      '${_trim(record.weightKg)} kg',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options',
                onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 20, color: AppColors.error),
                        SizedBox(width: 12),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}