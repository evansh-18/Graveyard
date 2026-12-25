import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('skeleton shimmers then cross-fades into content', (
    tester,
  ) async {
    var loading = true;
    await tester.pumpWidget(
      gyHarness(
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GySkeleton(
                  isLoading: loading,
                  width: 180,
                  height: 18,
                  child: const Text('Loaded copy'),
                ),
                GyButton(
                  label: 'Finish',
                  onPressed: () => setState(() => loading = false),
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(GySkeleton), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Loaded copy'), findsOneWidget);
  });

  testWidgets('loaders render and keep ticking', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GyDotsLoader(),
            SizedBox(width: 12),
            GyPulseLoader(),
            SizedBox(width: 12),
            GyRingLoader(),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(GyDotsLoader), findsOneWidget);
    expect(find.byType(GyPulseLoader), findsOneWidget);
    expect(find.byType(GyRingLoader), findsOneWidget);
  });

  testWidgets('reduced motion renders static loader frames', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GySkeleton(width: 120, height: 14),
            GyDotsLoader(),
            GyPulseLoader(),
            GyRingLoader(),
          ],
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(GySkeleton), findsOneWidget);
    expect(find.byType(GyDotsLoader), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
