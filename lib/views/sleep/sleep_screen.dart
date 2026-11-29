import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/record_styles.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../models/sleep_model.dart';
import '../../viewmodels/sleep_viewmodel.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_badge.dart';
import '../../widgets/date_filter_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/section_title.dart';
import 'sleep_form_screen.dart';

/// Sleep tracker: last night, weekly summary and sleep history.
class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  void _openForm(BuildContext context, {SleepModel? existing}) {
    final viewModel = context.read<SleepViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: viewModel,
          child: SleepFormScreen(existing: existing),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, SleepModel record) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete sleep record?',
      message: 'This will delete your sleep record for the night ending '
          '${DateFormat('d MMMM yyyy').format(record.date)}.',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<SleepViewModel>();
    viewModel.delete(record);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Sleep record deleted'),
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
    final viewModel = context.read<SleepViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.searchDate ?? DateKeys.today(),
      firstDate: DateTime(2020),
      lastDate: DateKeys.today(),
      helpText: 'Find a night (wake-up date)',
    );
    if (picked != null) viewModel.setSearchDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<SleepViewModel>();
    final records = viewModel.records;
    final searchDate = viewModel.searchDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep'),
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
                _LastNightCard(
                  record: viewModel.lastNight,
                  targetMinutes: viewModel.targetMinutes,
                  onTap: () => _openForm(context, existing: viewModel.lastNight),
                ),
                const SizedBox(height: 16),
                _WeekCard(
                  summary: viewModel.weekSummary,
                  targetMinutes: viewModel.targetMinutes,
                ),
                const SizedBox(height: 24),
                const SectionTitle('Sleep history'),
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
                if (records.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.bedtime_outlined,
                    title: viewModel.hasActiveFilter
                        ? 'No records found'
                        : 'No sleep recorded yet',
                    message: viewModel.hasActiveFilter
                        ? 'Try a different date or filter.'
                        : 'Tap Add to record last night\'s sleep.',
                  )
                else
                  for (final record in records)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SleepTile(
                        record: record,
                        progress: viewModel.progressFor(record),
                        onEdit: () => _openForm(context, existing: record),
                        onDelete: () => _delete(context, record),
                      ),
                    ),
                if (records.isNotEmpty)
                  Text(
                    'Each record belongs to the date you woke up.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
    );
  }
}

/// Small coloured label showing the sleep quality.
class SleepQualityBadge extends StatelessWidget {
  const SleepQualityBadge({super.key, required this.quality});

  final SleepQuality quality;

  @override
  Widget build(BuildContext context) {
    final color = RecordStyles.sleepQualityColor(quality);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        quality.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LastNightCard extends StatelessWidget {
  const _LastNightCard({
    required this.record,
    required this.targetMinutes,
    required this.onTap,
  });

  final SleepModel? record;
  final int targetMinutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final sleep = record;
    final progress = (sleep == null || targetMinutes <= 0)
        ? 0.0
        : (sleep.durationMinutes / targetMinutes).clamp(0.0, 1.0).toDouble();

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
                    'Last night',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  if (sleep != null)
                    SleepQualityBadge(quality: sleep.quality)
                  else
                    const Text(
                      'Add',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                sleep == null
                    ? 'No sleep recorded for last night'
                    : '${Formatters.duration(sleep.durationMinutes)} of '
                        '${Formatters.duration(targetMinutes)}',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: AppColors.sleep,
                backgroundColor: AppColors.sleep.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 8),
              Text(
                sleep == null
                    ? 'Sleep target: ${Formatters.duration(targetMinutes)}'
                    : '${Formatters.time(sleep.bedtime)} → '
                        '${Formatters.time(sleep.wakeTime)} · '
                        '${(progress * 100).round()}% of your target',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.summary, required this.targetMinutes});

  final SleepWeekSummary summary;
  final int targetMinutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final averageQuality = summary.averageQuality;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This week',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _WeekBars(days: summary.days, targetMinutes: targetMinutes),
            const SizedBox(height: 16),
            Row(
              children: [
                _Stat(
                  label: 'Average',
                  value: summary.nightsLogged == 0
                      ? '—'
                      : Formatters.duration(summary.averageMinutes),
                ),
                _Stat(label: 'Nights logged', value: '${summary.nightsLogged}/7'),
                _Stat(
                  label: 'Met target',
                  value: '${summary.nightsMetTarget}',
                ),
                _Stat(
                  label: 'Quality',
                  value: averageQuality?.label ?? '—',
                  color: averageQuality == null
                      ? null
                      : RecordStyles.sleepQualityColor(averageQuality),
                ),
              ],
            ),
            if (summary.nightsLogged == 0) ...[
              const SizedBox(height: 12),
              Text(
                'No sleep recorded this week yet.',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Simple 7-day bar chart. Days without data show a short grey stub,
/// so "no data" looks different from a short sleep.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days, required this.targetMinutes});

  final List<SleepDay> days;
  final int targetMinutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const maxHeight = 80.0;
    const maxMinutes = 12 * 60;

    return SizedBox(
      height: maxHeight + 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 18,
                    height: day.minutes == null
                        ? 4
                        : (day.minutes!.clamp(0, maxMinutes) / maxMinutes) *
                                maxHeight +
                            4,
                    decoration: BoxDecoration(
                      color: day.minutes == null
                          ? theme.colorScheme.outlineVariant
                          : (day.minutes! >= targetMinutes
                              ? AppColors.sleep
                              : AppColors.sleep.withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('E').format(day.day).substring(0, 2),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: DateKeys.isSameDay(day.day, DateKeys.today())
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800, color: color),
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SleepTile extends StatelessWidget {
  const _SleepTile({
    required this.record,
    required this.progress,
    required this.onEdit,
    required this.onDelete,
  });

  final SleepModel record;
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
              DateBadge(date: record.date, color: AppColors.sleep),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            Formatters.duration(record.durationMinutes),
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${Formatters.time(record.bedtime)} → '
                            '${Formatters.time(record.wakeTime)}',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: muted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SleepQualityBadge(quality: record.quality),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: AppColors.sleep,
                      backgroundColor: AppColors.sleep.withValues(alpha: 0.15),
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