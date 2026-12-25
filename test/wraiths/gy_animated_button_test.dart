import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('renders idle, loading, success, and error states', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          onPressed: () {},
        ),
      ),
    );
    expect(find.text('Save'), findsOneWidget);

    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          state: GyAnimatedButtonState.loading,
          onPressed: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GyRingLoader), findsOneWidget);

    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          successLabel: 'Saved',
          state: GyAnimatedButtonState.success,
          onPressed: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          errorLabel: 'Retry',
          state: GyAnimatedButtonState.error,
          onPressed: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('taps only while idle', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Go',
          onPressed: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);

    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Go',
          state: GyAnimatedButtonState.loading,
          onPressed: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });

  testWidgets('error shake progresses then settles', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          state: GyAnimatedButtonState.error,
          onPressed: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('reduced motion still shows success without throwing',
      (tester) async {
    await tester.pumpWidget(
      gyHarness(
        GyAnimatedButton(
          label: 'Save',
          state: GyAnimatedButtonState.success,
          onPressed: () {},
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });
}
