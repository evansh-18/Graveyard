import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('expands from a compact pill into a banner', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyDynamicToast(
          title: 'Saved',
          subtitle: 'Relic stored',
          tone: GyTone.success,
          actionLabel: 'Undo',
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Relic stored'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('show inserts an overlay toast and dismisses it', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        Builder(
          builder: (context) {
            return GyButton(
              label: 'Notify',
              onPressed: () {
                GyDynamicToast.show(
                  context,
                  title: 'Hello wraith',
                  subtitle: 'From overlay',
                  duration: const Duration(seconds: 4),
                );
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Notify'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('Hello wraith'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(GyDynamicToast).last,
              matching: find.byType(DecoratedBox),
            ),
          )
          .height,
      lessThan(120),
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Hello wraith'), findsNothing);
  });

  testWidgets('GyToastOverlay.show and dismissAll work', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        Builder(
          builder: (context) {
            return GyButton(
              label: 'Overlay',
              onPressed: () {
                GyToastOverlay.show(
                  context,
                  title: 'Overlay toast',
                  tone: GyTone.warning,
                  duration: const Duration(seconds: 5),
                );
              },
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Overlay'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Overlay toast'), findsOneWidget);
    GyToastOverlay.dismissAll();
    await tester.pump();
    expect(find.text('Overlay toast'), findsNothing);
  });

  testWidgets('reduced motion still opens the banner', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyDynamicToast(title: 'Quiet', tone: GyTone.error),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.text('Quiet'), findsOneWidget);
  });
}
