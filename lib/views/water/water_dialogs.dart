import 'package:material_ui/material_ui.dart';
import '../../core/validators/validators.dart';
import '../../widgets/custom_input_field.dart';

/// Result of the add/edit water dialog.
class WaterEntry {
  final int amountMl;
  final TimeOfDay time;

  const WaterEntry(this.amountMl, this.time);
}

/// Dialog for a custom amount, or for editing an existing drink.
class WaterAmountDialog extends StatefulWidget {
  const WaterAmountDialog({
    super.key,
    required this.title,
    required this.isToday,
    this.initialAmount,
    this.initialTime,
  });

  final String title;
  final bool isToday;
  final int? initialAmount;
  final TimeOfDay? initialTime;

  @override
  State<WaterAmountDialog> createState() => _WaterAmountDialogState();
}

class _WaterAmountDialogState extends State<WaterAmountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController = TextEditingController(
      text: widget.initialAmount == null ? '' : '${widget.initialAmount}');
  late TimeOfDay _time = widget.initialTime ??
      (widget.isToday ? TimeOfDay.now() : const TimeOfDay(hour: 12, minute: 0));
  String? _timeError;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeError = null;
      });
    }
  }

  bool get _isFutureTime {
    if (!widget.isToday) return false;
    final now = TimeOfDay.now();
    return _time.hour * 60 + _time.minute > now.hour * 60 + now.minute;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_isFutureTime) {
      setState(() => _timeError = 'This time is in the future');
      return;
    }
    Navigator.pop(
      context,
      WaterEntry(int.parse(_amountController.text.trim()), _time),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomInputField(
                controller: _amountController,
                label: 'Amount (ml)',
                icon: Icons.water_drop_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                helperText: 'Between 50 and 2,000 ml',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'an amount', min: 50, max: 2000),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickTime,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Time',
                    prefixIcon: const Icon(Icons.schedule),
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                    errorText: _timeError,
                  ),
                  child: Text(_time.format(context)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

/// Dialog for changing the personal daily water target.
class WaterTargetDialog extends StatefulWidget {
  const WaterTargetDialog({super.key, required this.currentTarget});

  final int currentTarget;

  @override
  State<WaterTargetDialog> createState() => _WaterTargetDialogState();
}

class _WaterTargetDialogState extends State<WaterTargetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: '${widget.currentTarget}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Daily water target'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Water needs vary from person to person, depending on body '
                'size, activity and climate. Choose a target that suits you.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              CustomInputField(
                controller: _controller,
                label: 'Target (ml)',
                icon: Icons.flag_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                helperText: 'Between 500 and 6,000 ml',
                validator: (value) => Validators.wholeNumber(value,
                    field: 'a target', min: 500, max: 6000),
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}