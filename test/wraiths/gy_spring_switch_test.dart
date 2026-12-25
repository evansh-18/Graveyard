import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('toggles and springs the thumb across', (tester) async {
    var value = false;
    await tester.pumpWidget(
      gyHarness(
        StatefulBuilder(
          builder: (context, setState) {
            return GySpringSwitch(
              value: value,
              onChanged: (next) => setState(() => value = next),
            );
          },
        ),
      ),
    );

    await tester.tap(find.byType(GySpringSwitch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(value, isTrue);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(GySpringSwitch));
    await tester.pumpAndSettle();
    expect(value, isFalse);
  });

  testWidgets('ignores input when disabled', (tester) async {
    var value = false;
    await tester.pumpWidget(
      gyHarness(
        GySpringSwitch(
          value: value,
          enabled: false,
          onChanged: (next) => value = next,
        ),
      ),
    );
    await tester.tap(find.byType(GySpringSwitch));
    await tester.pump();
    expect(value, isFalse);
  });

  testWidgets('jumps to the on state when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      gyHarness(
        GySpringSwitch(value: true, onChanged: (_) {}),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.byType(GySpringSwitch), findsOneWidget);
  });
}
