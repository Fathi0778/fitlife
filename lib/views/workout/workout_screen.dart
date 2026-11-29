import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/record_styles.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../models/workout_model.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_filter_bar.dart';
import '../../widgets/empty_state_widget.dart';
import 'workout_form_screen.dart';

/// Workout tracker: weekly progress plus a filterable workout history.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  void _openForm(BuildContext context, {WorkoutModel? existing}) {
    final viewModel = context.read<WorkoutViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: viewModel,
          child: WorkoutFormScreen(existing: existing),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WorkoutModel workout) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete workout?',
      message: 'This will delete your ${workout.type.label.toLowerCase()} '
          'workout on ${DateFormat('d MMMM yyyy').format(workout.date)}.',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<WorkoutViewModel>();
    viewModel.delete(workout);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
           content: const Text('Workout deleted'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => viewModel.restore(workout),
          ),
        ),
      );
  }

  Future<void> _searchByDate(BuildContext context) async {
    final viewModel = context.read<WorkoutViewModel>();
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
    final viewModel = context.watch<WorkoutViewModel>();
    final records = viewModel.records;
    final searchDate = viewModel.searchDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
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
                _WeekCard(viewModel: viewModel),
                const SizedBox(height: 20),
                _TypeFilterBar(
                  selected: viewModel.typeFilter,
                  onSelected: viewModel.setTypeFilter,
                ),
                const SizedBox(height: 8),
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
                      '${records.length == 1 ? 'workout' : 'workouts'} · '
                      'total ${Formatters.duration(viewModel.totalMinutes)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                if (records.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.fitness_center,
                    title: viewModel.hasActiveFilter
                        ? 'No workouts found'
                        : 'No workouts yet',
                    message: viewModel.hasActiveFilter
                        ? 'Try a different type, date or filter.'
                        : 'Tap Add to record your first workout.',
                  )
                else
                  for (final workout in records)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WorkoutTile(
                        workout: workout,
                        onEdit: () => _openForm(context, existing: workout),
                        onDelete: () => _delete(context, workout),
                      ),
                    ),
              ],
            ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.viewModel});

  final WorkoutViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = viewModel.goals.weeklyWorkoutMinutes;
    final remaining = (goal - viewModel.weekMinutes).clamp(0, goal);
    final count = viewModel.thisWeek.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'This week',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '$count ${count == 1 ? 'workout' : 'workouts'}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${Formatters.duration(viewModel.weekMinutes)} of '
              '${Formatters.duration(goal)}',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: viewModel.weekProgress,
              minHeight: 8,
              color: AppColors.workout,
              backgroundColor: AppColors.workout.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Text(
              viewModel.weekProgress >= 1
                  ? '🎉 Weekly workout goal reached!'
                  : '${Formatters.duration(remaining)} to reach your weekly goal',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeFilterBar extends StatelessWidget {
  const _TypeFilterBar({required this.selected, required this.onSelected});

  final WorkoutType? selected;
  final ValueChanged<WorkoutType?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All types'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final type in WorkoutType.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                showCheckmark: false,
                avatar: Icon(RecordStyles.workoutIcon(type), size: 18),
                label: Text(type.label),
                selected: selected == type,
                onSelected: (_) => onSelected(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile({
    required this.workout,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkoutModel workout;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final calories = workout.calories;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.workout.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  RecordStyles.workoutIcon(workout.type),
                  color: AppColors.workout,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            workout.type.label,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (workout.isPending)
                          Tooltip(
                            message: 'Saved on this device, waiting to sync',
                            child: Icon(Icons.cloud_upload_outlined,
                                size: 18, color: muted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormat('EEE, d MMM').format(workout.date)} · '
                      '${workout.intensity.label} intensity',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Pill(
                          icon: Icons.timer_outlined,
                          text: Formatters.duration(workout.durationMinutes),
                        ),
                        if (calories != null)
                          _Pill(
                            icon: Icons.local_fire_department_outlined,
                            text: '${Formatters.number(calories)} kcal',
                          ),
                      ],
                    ),
                    if (workout.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        workout.notes,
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.workout.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.workout),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}