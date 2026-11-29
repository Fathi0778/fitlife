import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../models/water_model.dart';
import '../../viewmodels/water_viewmodel.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/section_title.dart';
import '../../widgets/water_progress_widget.dart';
import 'water_dialogs.dart';

/// Water tracker: daily progress, quick add, records and 7-day history.
class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  static String dayLabel(DateTime day) {
    final today = DateKeys.today();
    if (DateKeys.isSameDay(day, today)) return 'Today';
    if (DateKeys.isSameDay(
        day, DateTime(today.year, today.month, today.day - 1))) {
      return 'Yesterday';
    }
    return DateFormat('EEE, d MMM').format(day);
  }

  void _add(BuildContext context, int amountMl, {TimeOfDay? time}) {
    final reached = context.read<WaterViewModel>().add(amountMl, time: time);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(reached
              ? '🎉 Well done! You reached your water target.'
              : 'Added $amountMl ml of water'),
        ),
      );
  }

  Future<void> _addCustom(BuildContext context) async {
    final viewModel = context.read<WaterViewModel>();
    final entry = await showDialog<WaterEntry>(
      context: context,
      builder: (_) => WaterAmountDialog(
        title: 'Add water',
        isToday: viewModel.isToday,
      ),
    );
    if (entry != null && context.mounted) {
      _add(context, entry.amountMl, time: entry.time);
    }
  }

  Future<void> _edit(BuildContext context, WaterModel record) async {
    final viewModel = context.read<WaterViewModel>();
    final entry = await showDialog<WaterEntry>(
      context: context,
      builder: (_) => WaterAmountDialog(
        title: 'Edit water',
        isToday: DateKeys.isSameDay(record.date, DateKeys.today()),
        initialAmount: record.amountMl,
        initialTime: TimeOfDay.fromDateTime(record.consumedAt),
      ),
    );
    if (entry == null || !context.mounted) return;
    viewModel.update(record, amountMl: entry.amountMl, time: entry.time);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Water record updated')));
  }

  Future<void> _delete(BuildContext context, WaterModel record) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete water record?',
      message: 'This will delete ${record.amountMl} ml recorded at '
          '${Formatters.time(record.consumedAt)}.',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<WaterViewModel>();
    viewModel.delete(record);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Water record deleted'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => viewModel.restore(record),
          ),
        ),
      );
  }

  Future<void> _changeTarget(BuildContext context) async {
    final viewModel = context.read<WaterViewModel>();
    final target = await showDialog<int>(
      context: context,
      builder: (_) => WaterTargetDialog(currentTarget: viewModel.target),
    );
    if (target == null || !context.mounted) return;
    viewModel.updateTarget(target);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text('Water target set to ${Formatters.number(target)} ml')));
  }

  Future<void> _pickDay(BuildContext context) async {
    final viewModel = context.read<WaterViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateKeys.today(),
    );
    if (picked != null) viewModel.selectDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WaterViewModel>();
    final records = viewModel.selectedRecords;

    return Scaffold(
      appBar: AppBar(title: const Text('Water')),
      body: !viewModel.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _DaySelector(
                  label: dayLabel(viewModel.selectedDate),
                  canGoForward: !viewModel.isToday,
                  onPrevious: viewModel.previousDay,
                  onNext: viewModel.nextDay,
                  onPick: () => _pickDay(context),
                ),
                const SizedBox(height: 12),
                _ProgressCard(
                  viewModel: viewModel,
                  onChangeTarget: () => _changeTarget(context),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _add(context, 250),
                        child: const Text('+250 ml'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _add(context, 500),
                        child: const Text('+500 ml'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _addCustom(context),
                        child: const Text('Custom'),
                      ),
                    ),
                  ],
                ),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    viewModel.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: 24),
                SectionTitle('Records · ${dayLabel(viewModel.selectedDate)}'),
                if (records.isEmpty)
                  const Card(
                    child: EmptyStateWidget(
                      icon: Icons.water_drop_outlined,
                      title: 'No water recorded',
                      message: 'Use the buttons above to add water for this day.',
                    ),
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < records.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _WaterTile(
                            record: records[i],
                            onEdit: () => _edit(context, records[i]),
                            onDelete: () => _delete(context, records[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                const SectionTitle('Last 7 days'),
                _HistoryCard(viewModel: viewModel),
              ],
            ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({
    required this.label,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  final String label;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous day',
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Expanded(
          child: TextButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.event, size: 18),
            label: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next day',
          icon: const Icon(Icons.chevron_right),
          onPressed: canGoForward ? onNext : null,
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.viewModel, required this.onChangeTarget});

  final WaterViewModel viewModel;
  final VoidCallback onChangeTarget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            WaterProgressWidget(
              currentMl: viewModel.selectedTotal,
              targetMl: viewModel.target,
              width: 104,
              height: 156,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${Formatters.number(viewModel.selectedTotal)} ml',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    'of ${Formatters.number(viewModel.target)} ml target',
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    viewModel.isGoalReached
                        ? '🎉 Target reached. Great job!'
                        : '${Formatters.number(viewModel.remaining)} ml remaining',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: viewModel.isGoalReached
                          ? AppColors.primary
                          : AppColors.water,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: onChangeTarget,
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: const Text('Change target'),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterTile extends StatelessWidget {
  const _WaterTile({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final WaterModel record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return ListTile(
      onTap: onEdit,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.water.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.water_drop_outlined, color: AppColors.water),
      ),
      title: Text(
        '${Formatters.number(record.amountMl)} ml',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(Formatters.time(record.consumedAt)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (record.isPending)
            Tooltip(
              message: 'Saved on this device, waiting to sync',
              child: Icon(Icons.cloud_upload_outlined, size: 18, color: muted),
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
                    Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                    SizedBox(width: 12),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.viewModel});

  final WaterViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final summary in viewModel.lastSevenDays)
            InkWell(
              onTap: () => viewModel.selectDate(summary.day),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      child: Text(
                        WaterScreen.dayLabel(summary.day),
                        style: TextStyle(
                          fontWeight: DateKeys.isSameDay(
                                  summary.day, viewModel.selectedDate)
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: viewModel.progressFor(summary.totalMl),
                        minHeight: 8,
                        color: AppColors.water,
                        backgroundColor: AppColors.water.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 72,
                      child: Text(
                        summary.count == 0
                            ? 'No data'
                            : '${Formatters.number(summary.totalMl)} ml',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: summary.count == 0 ? muted : null,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}