import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/utils/date_keys.dart';
import '../../core/validators/validators.dart';
import '../../models/activity_model.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/date_picker_field.dart';
import '../../widgets/info_banner.dart';

/// Add or edit one day's activity.
class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key, this.existing});

  /// The record being edited, or null when adding.
  final ActivityModel? existing;

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _stepsController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _date;

  /// Another record that already exists on the selected date.
  ActivityModel? _sameDayRecord;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _date = existing?.date ?? DateKeys.today();
    if (existing != null) {
      _fill(existing);
    } else {
      _checkSameDay();
    }
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _fill(ActivityModel record) {
    _stepsController.text = '${record.steps}';
    _caloriesController.text = '${record.calories}';
    _notesController.text = record.notes;
  }

  /// One record per day: if the chosen day already has a record, load it
  /// so the user updates it instead of creating a duplicate.
  void _checkSameDay() {
    final record = context.read<ActivityViewModel>().recordFor(_date);
    _sameDayRecord =
        (record != null && record.id != widget.existing?.id) ? record : null;
    final sameDay = _sameDayRecord;
    if (sameDay != null) _fill(sameDay);
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _date = date;
      _checkSameDay();
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (DateKeys.isFuture(_date)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Future dates cannot be used.')),
      );
      return;
    }

    context.read<ActivityViewModel>().save(
          date: _date,
          steps: int.parse(_stepsController.text.trim()),
          calories: int.parse(_caloriesController.text.trim()),
          notes: _notesController.text,
          original: widget.existing,
        );

    final updated = _isEditing || _sameDayRecord != null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(updated ? 'Activity updated' : 'Activity saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit activity' : 'Add activity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DatePickerField(
                  label: 'Date',
                  value: _date,
                  onChanged: _onDateChanged,
                ),
                if (_sameDayRecord != null) ...[
                  const SizedBox(height: 12),
                  const InfoBanner(
                    message: 'You already have a record for this day. '
                        'Saving will update it.',
                  ),
                ],
                const SizedBox(height: 16),
                CustomInputField(
                  controller: _stepsController,
                  label: 'Steps',
                  icon: Icons.directions_walk,
                  keyboardType: TextInputType.number,
                  helperText: 'Between 0 and 100,000',
                  validator: (value) => Validators.wholeNumber(value,
                      field: 'your steps', min: 0, max: 100000),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: _caloriesController,
                  label: 'Calories burned (kcal)',
                  icon: Icons.local_fire_department_outlined,
                  keyboardType: TextInputType.number,
                  helperText: 'Everyday movement only, between 0 and 10,000. '
                      'Workout calories are added separately.',
                  validator: (value) => Validators.wholeNumber(value,
                      field: 'calories burned', min: 0, max: 10000),
                ),
                const SizedBox(height: 16),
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
                  label: _isEditing || _sameDayRecord != null
                      ? 'Update activity'
                      : 'Save activity',
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}