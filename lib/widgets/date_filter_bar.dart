import 'package:material_ui/material_ui.dart';
import '../core/utils/date_filter.dart';
import '../core/utils/date_keys.dart';
import '../core/utils/formatters.dart';

/// Row of filter chips: All, Today, This week, This month, Custom range.
class DateFilterBar extends StatelessWidget {
  const DateFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onCustomRange,
    this.customRange,
  });

  final DateFilter selected;
  final DateTimeRange? customRange;
  final ValueChanged<DateFilter> onSelected;
  final ValueChanged<DateTimeRange> onCustomRange;

  Future<void> _pickRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateKeys.today(),
      initialDateRange: customRange,
    );
    if (range != null) onCustomRange(range);
  }

  String _label(DateFilter filter) {
    final range = customRange;
    if (filter == DateFilter.custom && range != null) {
      return '${Formatters.shortDate(range.start)} – '
          '${Formatters.shortDate(range.end)}';
    }
    return filter.label;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in DateFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_label(filter)),
                selected: filter == selected,
                onSelected: (_) {
                  if (filter == DateFilter.custom) {
                    _pickRange(context);
                  } else {
                    onSelected(filter);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}