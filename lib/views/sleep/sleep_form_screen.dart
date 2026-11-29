import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_keys.dart';
import '../../core/utils/formatters.dart';
import '../../core/validators/sleep_validator.dart';
import '../../models/sleep_model.dart';
import '../../viewmodels/sleep_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/date_picker_field.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/time_picker_field.dart';

/// Add or edit one night's sleep.
class SleepFormScreen extends StatefulWidget {
  const SleepFormScreen({super.key, this.existing});

  /// The record being edited, or null when adding.
  final SleepModel? existing;

  @override
  State<SleepFormScreen> createState() => _SleepFormScreenState();
}

class _SleepFormScreenState extends State<SleepFormScreen> {
  final _notesController = TextEditingController();

  late DateTime _wakeDate;
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 6, minute: 30);
  SleepQuality _quality = SleepQuality.good;

  /// Another record that already exists for the selected night.
  SleepModel? _sameNightRecord;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _wakeDate = existing?.date ?? DateKeys.today();
    if (existing != null) {
      _fill(existing);
    } else {
      _checkSameNight();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _fill(SleepModel record) {
    _bedtime = TimeOfDay.fromDateTime(record.bedtime);
    _wakeTime = TimeOfDay.fromDateTime(record.wakeTime);
    _quality = record.quality;
    _notesController.text = record.notes;
  }

  /// One record per night: if this night already has one, load it so the
  /// user updates it instead of creating a duplicate.
  void _checkSameNight() {
    final record = context.read<SleepViewModel>().recordFor(_wakeDate);
    _sameNightRecord =
        (record != null && record.id != widget.existing?.id) ? record : null;
    final sameNight = _sameNightRecord;
    if (sameNight != null) _fill(sameNight);
  }

  /// Builds the session from the current inputs to preview the duration.
  SleepModel get _preview => SleepModel.create(
        wakeDate: _wakeDate,
        bedHour: _bedtime.hour,
        bedMinute: _bedtime.minute,
        wakeHour: _wakeTime.hour,
        wakeMinute: _wakeTime.minute,
        quality: _quality,
      );

  String? get _timeError => SleepValidator.validate(
        wakeDate: _wakeDate,
        bedHour: _bedtime.hour,
        bedMinute: _bedtime.minute,
        wakeHour: _wakeTime.hour,
        wakeMinute: _wakeTime.minute,
      );

  void _save() {
    FocusScope.of(context).unfocus();
    final error = _timeError;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    context.read<SleepViewModel>().save(
          wakeDate: _wakeDate,
          bedtime: _bedtime,
          wakeTime: _wakeTime,
          quality: _quality,
          notes: _notesController.text,
          original: widget.existing,
        );

    final updated = _isEditing || _sameNightRecord != null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(updated ? 'Sleep updated' : 'Sleep saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle =
        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    final preview = _preview;
    final error = _timeError;
    final startsPreviousDay =
        !DateKeys.isSameDay(preview.bedtime, preview.wakeTime);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit sleep' : 'Add sleep')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DatePickerField(
                label: 'Wake-up date',
                value: _wakeDate,
                onChanged: (date) => setState(() {
                  _wakeDate = date;
                  _checkSameNight();
                }),
              ),
              const SizedBox(height: 6),
              Text(
                'The morning you woke up.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (_sameNightRecord != null) ...[
                const SizedBox(height: 12),
                const InfoBanner(
                  message: 'You already have a record for this night. '
                      'Saving will update it.',
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TimePickerField(
                      label: 'Bedtime',
                      icon: Icons.bedtime_outlined,
                      value: _bedtime,
                      onChanged: (time) => setState(() => _bedtime = time),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TimePickerField(
                      label: 'Wake-up',
                      icon: Icons.wb_sunny_outlined,
                      value: _wakeTime,
                      onChanged: (time) => setState(() => _wakeTime = time),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _DurationPreview(
                minutes: preview.durationMinutes,
                bedtimeNote: startsPreviousDay
                    ? 'Bedtime on ${DateFormat('EEE, d MMM').format(preview.bedtime)}'
                    : 'Bedtime on the same day',
                error: error,
              ),
              const SizedBox(height: 20),
              Text('Sleep quality', style: labelStyle),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<SleepQuality>(
                  showSelectedIcon: false,
                  segments: [
                    for (final quality in SleepQuality.values)
                      ButtonSegment(value: quality, label: Text(quality.label)),
                  ],
                  selected: {_quality},
                  onSelectionChanged: (selection) =>
                      setState(() => _quality = selection.first),
                ),
              ),
              const SizedBox(height: 20),
              CustomInputField(
                controller: _notesController,
                label: 'Notes (optional)',
                icon: Icons.notes,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                maxLines: 3,
                maxLength: 200,
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: _isEditing || _sameNightRecord != null
                    ? 'Update sleep'
                    : 'Save sleep',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DurationPreview extends StatelessWidget {
  const _DurationPreview({
    required this.minutes,
    required this.bedtimeNote,
    required this.error,
  });

  final int minutes;
  final String bedtimeNote;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = error;
    if (message != null) {
      return InfoBanner(
        message: message,
        icon: Icons.error_outline,
        color: AppColors.error,
      );
    }
    return InfoBanner(
      message: 'Duration: ${Formatters.duration(minutes)} · $bedtimeNote',
      icon: Icons.timelapse,
      color: AppColors.sleep,
    );
  }
}