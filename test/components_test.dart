import 'package:fitlife/viewmodels/dashboard_viewmodel.dart';
import 'package:fitlife/widgets/health_progress_ring.dart';
import 'package:fitlife/widgets/health_summary_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('HealthProgressRing', () {
    testWidgets('shows the completion percentage', (tester) async {
      await tester.pumpWidget(_wrap(const HealthProgressRing(progress: 0.75)));
      await tester.pumpAndSettle();
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('caps progress at 100%', (tester) async {
      await tester.pumpWidget(_wrap(const HealthProgressRing(progress: 1.6)));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
    });
  });

  group('HealthSummaryCard', () {
    testWidgets('shows "No data" when nothing is recorded', (tester) async {
      await tester.pumpWidget(_wrap(const HealthSummaryCard(
        title: 'Steps',
        icon: Icons.directions_walk,
        color: Colors.purple,
        currentValue: null,
        targetValue: 8000,
        unit: 'steps',
      )));
      expect(find.text('No data'), findsOneWidget);
    });

    testWidgets('shows a recorded zero differently from no data',
        (tester) async {
      await tester.pumpWidget(_wrap(const HealthSummaryCard(
        title: 'Steps',
        icon: Icons.directions_walk,
        color: Colors.purple,
        currentValue: 0,
        targetValue: 8000,
        unit: 'steps',
      )));
      expect(find.text('0 steps'), findsOneWidget);
      expect(find.text('No data'), findsNothing);
    });
  });

  group('Health score', () {
    test('averages goals and caps each one at 100%', () {
      // 150% counts as 100%: (1 + 0.5 + 0 + 1 + 0.5) / 5 = 0.6
      expect(DashboardViewModel.scoreFrom([1.5, 0.5, 0, 1, 0.5]), 0.6);
    });
  });
}