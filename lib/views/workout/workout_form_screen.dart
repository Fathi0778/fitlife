import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/record_styles.dart';
import '../../core/utils/date_keys.dart';
import '../../core/validators/validators.dart';
import '../../models/workout_model.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/date_picker_field.dart';

/// Add or edit one workout session.
class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key, this.existing});

  /// The workout being edited, or null when adding.
  final WorkoutModel? existing;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _date;
  late WorkoutType _type;
  late WorkoutIntensity _intensity;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _date = existing?.date ?? DateKeys.today();
    _type = existing?.type ?? WorkoutType.walking;
    _intensity = existing?.intensity ?? WorkoutIntensity.moderate;
    if (existing != null) {
      _durationController.text = '${existing.durationMinutes}';
      final calories = existing.calories;
      if (calories != null) _caloriesController.text = '$calories';
      _notesController.text = existing.notes;
    }
  }

  @override
  void dispose() {
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Calories are optional: empty is allowed, otherwise 0–5,000.
  String? _validateCalories(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return Validators.wholeNumber(value,
        field: 'calories burned', min: 0, max: 5000);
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

    final caloriesText = _caloriesController.text.trim();
    context.read<WorkoutViewModel>().save(
          original: widget.existing,
          date: _date,
          type: _type,
          durationMinutes: int.parse(_durationController.text.trim()),
          intensity: _intensity,
          calories: caloriesText.isEmpty ? null : int.parse(caloriesText),
          notes: _notesController.text,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Workout updated' : 'Workout saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle =
        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit workout' : 'Add workout')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Workout type', style: labelStyle),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in WorkoutType.values)
                      ChoiceChip(
                        showCheckmark: false,
                        avatar: Icon(RecordStyles.workoutIcon(type), size: 18),
                        label: Text(type.label),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                DatePickerField(
                  label: 'Workout date',
                  value: _date,
                  onChanged: (date) => setState(() => _date = date),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: _durationController,
                  label: 'Duration (minutes)',
                  icon: Icons.timer_outlined,
                  keyboardType: TextInputType.number,
                  helperText: 'Between 1 and 600 minutes',
                  validator: (value) => Validators.wholeNumber(value,
                      field: 'the duration', min: 1, max: 600),
                ),
                const SizedBox(height: 20),
                Text('Intensity', style: labelStyle),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<WorkoutIntensity>(
                    segments: [
                      for (final level in WorkoutIntensity.values)
                        ButtonSegment(value: level, label: Text(level.label)),
                    ],
                    selected: {_intensity},
                    onSelectionChanged: (selection) =>
                        setState(() => _intensity = selection.first),
                  ),
                ),
                const SizedBox(height: 20),
                CustomInputField(
                  controller: _caloriesController,
                  label: 'Calories burned (optional)',
                  icon: Icons.local_fire_department_outlined,
                  keyboardType: TextInputType.number,
                  helperText: 'Added to your daily calories together with '
                      'activity calories.',
                  validator: _validateCalories,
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
                  label: _isEditing ? 'Update workout' : 'Save workout',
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