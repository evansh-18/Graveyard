import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('invokes onTap and springs scale on press', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      gyHarness(
        GyPressable(
          onTap: () => taps++,
          child: const SizedBox(
            width: 80,
            height: 40,
            child: Text('Press me'),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(tester.getCenter(find.text('Press me')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final pressed = tester.widget<Transform>(
      find.descendant(
        of: find.byType(GyPressable),
        matching: find.byType(Transform),
      ),
    );
    expect(pressed.transform.entry(0, 0), lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('ignores taps when disabled', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      gyHarness(
        GyPressable(
          enabled: false,
          onTap: () => taps++,
          child: const Text('Nope'),
        ),
      ),
    );
    await tester.tap(find.text('Nope'));
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('skips scale animation when reduced motion is on', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        GyPressable(
          onTap: () {},
          child: const Text('Still'),
        ),
        disableAnimations: true,
      ),
    );
    final gesture = await tester.startGesture(tester.getCenter(find.text('Still')));
    await tester.pump();
    final pressed = tester.widget<Transform>(
      find.descendant(
        of: find.byType(GyPressable),
        matching: find.byType(Transform),
      ),
    );
    expect(pressed.transform.entry(0, 0), closeTo(0.96, 0.001));
    await gesture.up();
    await tester.pump();
  });
}
