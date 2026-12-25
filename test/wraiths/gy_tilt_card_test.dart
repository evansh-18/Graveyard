import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('renders on a squircle container and tilts on drag',
      (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyTiltCard(
          width: 220,
          height: 140,
          child: Text('Wraith'),
        ),
      ),
    );
    expect(find.text('Wraith'), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);

    final center = tester.getCenter(find.byType(GyTiltCard));
    final gesture = await tester.startGesture(center);
    await gesture.moveBy(const Offset(40, -20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    final transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(GyTiltCard),
        matching: find.byType(Transform),
      ).first,
    );
    expect(transform.transform, isNot(Matrix4.identity()));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion still tracks without throwing', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyTiltCard(
          width: 180,
          height: 120,
          child: Text('Still tilt'),
        ),
        disableAnimations: true,
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(GyTiltCard)),
    );
    await gesture.moveBy(const Offset(24, 12));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    expect(find.text('Still tilt'), findsOneWidget);
  });
}
