import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/record_styles.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_model.dart';
import '../../models/bmi_model.dart';
import '../../models/health_record_summary.dart';
import '../../models/sleep_model.dart';
import '../../models/water_model.dart';
import '../../models/workout_model.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/bmi_viewmodel.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../viewmodels/sleep_viewmodel.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_filter_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/section_title.dart';
import '../activity/activity_form_screen.dart';
import '../bmi/bmi_form_screen.dart';
import '../sleep/sleep_form_screen.dart';
import '../water/water_dialogs.dart';
import '../workout/workout_form_screen.dart';

/// History tab: every health record in one searchable, filterable timeline.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static String _dayLabel(DateTime day) {
    final today = DateKeys.today();
    if (DateKeys.isSameDay(day, today)) return 'Today';
    if (DateKeys.isSameDay(
        day, DateTime(today.year, today.month, today.day - 1))) {
      return 'Yesterday';
    }
    return DateFormat('EEE, d MMM yyyy').format(day);
  }

  Future<void> _searchByDate(BuildContext context) async {
    final viewModel = context.read<HistoryViewModel>();
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.searchDate ?? DateKeys.today(),
      firstDate: DateTime(2020),
      lastDate: DateKeys.today(),
      helpText: 'Find a day',
    );
    if (picked != null) viewModel.setSearchDate(picked);
  }

  /// Opens the matching tracker form, each with its own ViewModel.
  void _edit(BuildContext context, HealthRecordSummary record) {
    final uid = context.read<AuthViewModel>().user!.uid;
    final source = record.source;

    if (source is WaterModel) {
      _editWater(context, source);
      return;
    }

    final Widget? screen = switch (source) {
      ActivityModel activity => ChangeNotifierProvider(
          create: (_) => ActivityViewModel(uid: uid),
          child: ActivityFormScreen(existing: activity),
        ),
      WorkoutModel workout => ChangeNotifierProvider(
          create: (_) => WorkoutViewModel(uid: uid),
          child: WorkoutFormScreen(existing: workout),
        ),
      SleepModel sleep => ChangeNotifierProvider(
          create: (_) => SleepViewModel(uid: uid),
          child: SleepFormScreen(existing: sleep),
        ),
      BmiModel bmi => ChangeNotifierProvider(
          create: (_) => BmiViewModel(uid: uid),
          child: BmiFormScreen(existing: bmi),
        ),
      _ => null,
    };

    if (screen != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }
  }

  Future<void> _editWater(BuildContext context, WaterModel record) async {
    final viewModel = context.read<HistoryViewModel>();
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
    viewModel.updateWater(record, amountMl: entry.amountMl, time: entry.time);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Water record updated')));
  }

  Future<void> _delete(BuildContext context, HealthRecordSummary record) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${record.type.label.toLowerCase()} record?',
      message: 'This will permanently delete "${record.title}" '
          '(${record.detail}).',
    );
    if (!confirmed || !context.mounted) return;

    final viewModel = context.read<HistoryViewModel>();
    viewModel.delete(record);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${record.type.label} record deleted'),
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
    final theme = Theme.of(context);
    final viewModel = context.watch<HistoryViewModel>();
    final groups = viewModel.groupedRecords;
    final count = viewModel.records.length;
    final searchDate = viewModel.searchDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Search by date',
            icon: const Icon(Icons.event),
            onPressed: () => _searchByDate(context),
          ),
        ],
      ),
      body: !viewModel.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _SearchField(
                  initialQuery: viewModel.query,
                  onChanged: viewModel.setQuery,
                ),
                const SizedBox(height: 12),
                _CategoryBar(
                  selected: viewModel.category,
                  onSelected: viewModel.setCategory,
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
                if (count > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '$count ${count == 1 ? 'record' : 'records'} · newest first',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                if (groups.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.history,
                    title: viewModel.hasActiveFilter
                        ? 'No records found'
                        : 'No health records yet',
                    message: viewModel.hasActiveFilter
                        ? 'Try a different search, category, date or filter.'
                        : 'Records you add in the Track tab will appear here.',
                  )
                else
                  for (final (day, items) in groups) ...[
                    SectionTitle(_dayLabel(day)),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            _HistoryTile(
                              record: items[i],
                              onEdit: () => _edit(context, items[i]),
                              onDelete: () => _delete(context, items[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
              ],
            ),
    );
  }
}

/// Text search across record names, details and notes.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.initialQuery, required this.onChanged});

  final String initialQuery;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search records, e.g. running, 500 ml, notes',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
      ),
      onChanged: (value) {
        widget.onChanged(value);
        setState(() {}); // show or hide the clear button
      },
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelected});

  final HealthRecordType? selected;
  final ValueChanged<HealthRecordType?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All records'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final type in HealthRecordType.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                showCheckmark: false,
                avatar: Icon(
                  RecordStyles.icon(type),
                  size: 18,
                  color: RecordStyles.color(type),
                ),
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

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final HealthRecordSummary record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final color = RecordStyles.color(record.type);

    return ListTile(
      onTap: onEdit,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(RecordStyles.icon(record.type), size: 20, color: color),
      ),
      title: Text(
        record.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        record.hasTime
            ? '${record.detail} · ${Formatters.time(record.date)}'
            : record.detail,
      ),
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