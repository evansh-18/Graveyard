import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('selects segments and springs the thumb', (tester) async {
    var value = 'day';
    await tester.pumpWidget(
      gyHarness(
        StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 320,
              child: GySegmentedControl<String>(
                value: value,
                onChanged: (next) => setState(() => value = next),
                segments: const [
                  GySegment(
                    value: 'day',
                    label: 'Day',
                    icon: Icons.wb_sunny_outlined,
                  ),
                  GySegment(value: 'week', label: 'Week'),
                  GySegment(value: 'month', label: 'Month'),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Day'), findsOneWidget);
    await tester.tap(find.text('Week'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(value, 'week');
    await tester.pumpAndSettle();
    expect(find.text('Week'), findsOneWidget);
  });

  testWidgets('reduced motion jumps the thumb without settling delay', (
    tester,
  ) async {
    await tester.pumpWidget(
      gyHarness(
        SizedBox(
          width: 280,
          child: GySegmentedControl<int>(
            value: 1,
            onChanged: (_) {},
            size: GySegmentedSize.sm,
            segments: const [
              GySegment(value: 0, label: 'A'),
              GySegment(value: 1, label: 'B'),
            ],
          ),
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.text('B'), findsOneWidget);
  });
}
