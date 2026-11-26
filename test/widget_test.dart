import 'package:fitlife/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FitLife opens with the five navigation tabs', (tester) async {
    await tester.pumpWidget(const FitLifeApp());

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Track'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}