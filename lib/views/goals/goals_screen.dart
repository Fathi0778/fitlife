import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/validators/validators.dart';
import '../../models/goal_model.dart';
import '../../viewmodels/goal_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GoalViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Personal goals')),
      body: viewModel.isLoaded
          ? _GoalsForm(initialGoals: viewModel.goals)
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _GoalsForm extends StatefulWidget {
  const _GoalsForm({required this.initialGoals});

  final GoalModel initialGoals;

  @override
  State<_GoalsForm> createState() => _GoalsFormState();
}

class _GoalsFormState extends State<_GoalsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _stepsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _waterController;
  late final TextEditingController _sleepController;
  late final TextEditingController _workoutController;

  @override
  void initState() {
    super.initState();
    final goals = widget.initialGoals;
    _stepsController = TextEditingController(text: '${goals.dailySteps}');
    _caloriesController = TextEditingController(text: '${goals.dailyCalories}');
    _waterController = TextEditingController(text: '${goals.dailyWaterMl}');
    _sleepController =
        TextEditingController(text: Formatters.hours(goals.dailySleepHours));
    _workoutController =
        TextEditingController(text: '${goals.weeklyWorkoutMinutes}');
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    _sleepController.dispose();
    _workoutController.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final goals = GoalModel(
      dailySteps: int.parse(_stepsController.text.trim()),
      dailyCalories: int.parse(_caloriesController.text.trim()),
      dailyWaterMl: int.parse(_waterController.text.trim()),
      dailySleepHours:
          double.parse(_sleepController.text.trim().replaceAll(',', '.')),
      weeklyWorkoutMinutes: int.parse(_workoutController.text.trim()),
    );

    context.read<GoalViewModel>().saveGoals(goals);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goals saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Set targets that suit you. Your dashboard and progress are '
                'measured against these goals. The starting values are '
                'general suggestions, not medical advice.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              CustomInputField(
                controller: _stepsController,
                label: 'Daily steps',
                icon: Icons.directions_walk,
                keyboardType: TextInputType.number,
                helperText: 'Between 1,000 and 50,000 steps',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'a step goal', min: 1000, max: 50000),
              ),
              const SizedBox(height: 16),
              CustomInputField(
                controller: _caloriesController,
                label: 'Daily calories burned (kcal)',
                icon: Icons.local_fire_department_outlined,
                keyboardType: TextInputType.number,
                helperText: 'Between 50 and 5,000 kcal',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'a calorie goal', min: 50, max: 5000),
              ),
              const SizedBox(height: 16),
              CustomInputField(
                controller: _waterController,
                label: 'Daily water intake (ml)',
                icon: Icons.water_drop_outlined,
                keyboardType: TextInputType.number,
                helperText: 'Between 500 and 6,000 ml',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'a water goal', min: 500, max: 6000),
              ),
              const SizedBox(height: 16),
              CustomInputField(
                controller: _sleepController,
                label: 'Daily sleep (hours)',
                icon: Icons.bedtime_outlined,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                helperText: 'Between 4 and 12 hours, e.g. 7.5',
                validator: (value) => Validators.decimalNumber(value,
                    field: 'a sleep goal', min: 4, max: 12),
              ),
              const SizedBox(height: 16),
              CustomInputField(
                controller: _workoutController,
                label: 'Weekly workout (minutes)',
                icon: Icons.fitness_center,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                helperText: 'Between 10 and 2,000 minutes per week',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'a workout goal', min: 10, max: 2000),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 28),
              CustomButton(label: 'Save goals', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}