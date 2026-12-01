import 'package:fitlife/models/bmi_model.dart';
import 'package:fitlife/widgets/bmi_scale_indicator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('BMI scale draws with and without a value', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BmiScaleIndicator(bmi: 22.9)),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(BmiScaleIndicator), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BmiScaleIndicator(bmi: null)),
    ));
    expect(find.byType(BmiScaleIndicator), findsOneWidget);
  });

  test('category boundaries follow the standard adult ranges', () {
    expect(BmiModel.categoryFor(24.9), BmiCategory.healthy);
    expect(BmiModel.categoryFor(29.9), BmiCategory.overweight);
    expect(BmiModel.calculate(160, 80), 31.2);
    expect(BmiModel.categoryFor(31.2), BmiCategory.obese);
  });
}