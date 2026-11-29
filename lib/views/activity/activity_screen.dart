import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_model.dart';
import '../../models/goal_model.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_badge.dart';
import '../../widgets/date_filter_bar.dart';
import '../../widgets/empty_state_widget.dart';
import 'activity_form_screen.dart';

/// Activity tracker: today's progress plus a searchable, filterable list.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  void _openForm(BuildContext context, {ActivityModel? existing}) {
    final viewModel = context.read<ActivityViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: viewModel,
          child: ActivityFormScreen(existing: existing),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, ActivityModel record) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete activity?',
      message: 'This will delete your activity record for '
          '${DateFormat('d MMMM yyyy').format(record.date)}.',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<ActivityViewModel>();
    viewModel.delete(record);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Activity deleted'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => viewModel.restore(record),
          ),
        ),
      );
  }

  Future<void> _searchByDate(BuildContext context) async {
    final viewModel = context.read<ActivityViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.searchDate ?? DateKeys.today(),
      firstDate: DateTime(2020),
      lastDate: DateKeys.today(),
      helpText: 'Find a day',
    );
    if (picked != null) viewModel.setSearchDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ActivityViewModel>();
    final records = viewModel.records;
    final searchDate = viewModel.searchDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Search by date',
            icon: const Icon(Icons.event),
            onPressed: () => _searchByDate(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: !viewModel.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                _TodayCard(
                  record: viewModel.todayRecord,
                  goals: viewModel.goals,
                  onTap: () =>
                      _openForm(context, existing: viewModel.todayRecord),
                ),
                const SizedBox(height: 20),
                if (searchDate != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      avatar: const Icon(Icons.event, size: 18),
                      label: Text(
                          'Showing ${DateFormat('d MMM yyyy').format(searchDate)}'),
                      onDeleted: () => viewModel.setSearchDate(null),
                    ),
                  )
                else
                  DateFilterBar(
                    selected: viewModel.filter,
                    customRange: viewModel.customRange,
                    onSelected: viewModel.setFilter,
                    onCustomRange: viewModel.setCustomRange,
                  ),
                const SizedBox(height: 12),
                if (viewModel.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      viewModel.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                if (records.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${records.length} '
                      '${records.length == 1 ? 'record' : 'records'} · '
                      'average ${Formatters.number(viewModel.averageSteps)} steps',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                if (records.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.directions_walk,
                    title: viewModel.hasActiveFilter
                        ? 'No records found'
                        : 'No activity yet',
                    message: viewModel.hasActiveFilter
                        ? 'Try a different date or filter.'
                        : 'Tap Add to record your steps and calories.',
                  )
                else
                  for (final record in records)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ActivityTile(
                        record: record,
                        progress: viewModel.stepsProgress(record),
                        onEdit: () => _openForm(context, existing: record),
                        onDelete: () => _delete(context, record),
                      ),
                    ),
              ],
            ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.record,
    required this.goals,
    required this.onTap,
  });

  final ActivityModel? record;
  final GoalModel goals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = record;
    final progress = (today == null || goals.dailySteps <= 0)
        ? 0.0
        : (today.steps / goals.dailySteps).clamp(0.0, 1.0).toDouble();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Today',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    today == null ? 'Add' : 'Update',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                today == null
                    ? 'No activity recorded today'
                    : '${Formatters.number(today.steps)} of '
                        '${Formatters.number(goals.dailySteps)} steps',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: AppColors.steps,
                backgroundColor: AppColors.steps.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 8),
              Text(
                today == null
                    ? 'Daily goal: ${Formatters.number(goals.dailySteps)} steps'
                    : '${(progress * 100).round()}% of your step goal · '
                        '${Formatters.number(today.calories)} kcal from activity',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.record,
    required this.progress,
    required this.onEdit,
    required this.onDelete,
  });

  final ActivityModel record;
  final double progress;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateBadge(date: record.date, color: AppColors.steps),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${Formatters.number(record.steps)} steps',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (record.isPending)
                          Tooltip(
                            message: 'Saved on this device, waiting to sync',
                            child: Icon(Icons.cloud_upload_outlined,
                                size: 18, color: muted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatters.number(record.calories)} kcal from activity',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: AppColors.steps,
                      backgroundColor: AppColors.steps.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    if (record.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        record.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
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