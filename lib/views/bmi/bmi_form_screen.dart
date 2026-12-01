import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/utils/date_keys.dart';
import '../../core/validators/validators.dart';
import '../../models/bmi_model.dart';
import '../../viewmodels/bmi_viewmodel.dart';
import '../../widgets/bmi_scale_indicator.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/date_picker_field.dart';
import 'bmi_widgets.dart';

/// BMI calculator: shows the result live while typing, then saves it.
class BmiFormScreen extends StatefulWidget {
  const BmiFormScreen({super.key, this.existing});

  /// The record being edited, or null for a new calculation.
  final BmiModel? existing;

  @override
  State<BmiFormScreen> createState() => _BmiFormScreenState();
}

class _BmiFormScreenState extends State<BmiFormScreen> {
  static const double _minHeight = 100;
  static const double _maxHeight = 250;
  static const double _minWeight = 20;
  static const double _maxWeight = 300;

  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  late DateTime _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _date = existing?.date ?? DateKeys.today();

    final height =
        existing?.heightCm ?? context.read<BmiViewModel>().lastHeight;
    if (height != null) _heightController.text = _trim(height);
    if (existing != null) _weightController.text = _trim(existing.weightKg);

    // Recalculate the live preview whenever the user types.
    _heightController.addListener(_refresh);
    _weightController.addListener(_refresh);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  static String _trim(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// The BMI for the current inputs, or null if they are not valid yet.
  double? get _liveBmi {
    final height = _parse(_heightController.text);
    final weight = _parse(_weightController.text);
    if (height == null || weight == null) return null;
    if (height < _minHeight || height > _maxHeight) return null;
    if (weight < _minWeight || weight > _maxWeight) return null;
    return BmiModel.calculate(height, weight);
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

    context.read<BmiViewModel>().save(
          original: widget.existing,
          date: _date,
          heightCm: _parse(_heightController.text)!,
          weightKg: _parse(_weightController.text)!,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'BMI record updated' : 'BMI saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bmi = _liveBmi;

    return Scaffold(
      appBar: AppBar(
          title: Text(_isEditing ? 'Edit BMI record' : 'BMI calculator')),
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
                  onChanged: (date) => setState(() => _date = date),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: _heightController,
                  label: 'Height (cm)',
                  icon: Icons.height,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  helperText: 'Between 100 and 250 cm',
                  validator: (value) => Validators.decimalNumber(value,
                      field: 'your height', min: _minHeight, max: _maxHeight),
                ),
                const SizedBox(height: 16),
                CustomInputField(
                  controller: _weightController,
                  label: 'Weight (kg)',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  helperText: 'Between 20 and 300 kg',
                  validator: (value) => Validators.decimalNumber(value,
                      field: 'your weight', min: _minWeight, max: _maxWeight),
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your BMI',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        if (bmi == null)
                          Text(
                            'Enter a valid height and weight to see your BMI.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          )
                        else
                          Row(
                            children: [
                              Text(
                                bmi.toStringAsFixed(1),
                                style: theme.textTheme.headlineMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(width: 12),
                              BmiCategoryBadge(
                                  category: BmiModel.categoryFor(bmi)),
                            ],
                          ),
                        const SizedBox(height: 12),
                        BmiScaleIndicator(bmi: bmi),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  bmiDisclaimer,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: _isEditing ? 'Update record' : 'Save result',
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