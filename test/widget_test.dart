import 'package:fitlife/views/track/track_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Track screen lists all five health trackers', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TrackScreen()));

    for (final name in ['Activity', 'Workout', 'Water', 'Sleep', 'BMI']) {
      expect(find.text(name), findsOneWidget);
    }
  });
}