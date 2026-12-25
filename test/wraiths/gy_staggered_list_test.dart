import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('staggers children in with spring slide and fade', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const SizedBox(
          width: 240,
          child: GyStaggeredList(
            staggerDelay: Duration(milliseconds: 40),
            children: [
              Text('One'),
              Text('Two'),
              Text('Three'),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final first = tester.widget<Opacity>(
      find.ancestor(of: find.text('One'), matching: find.byType(Opacity)).first,
    );
    expect(first.opacity, lessThan(1));

    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pumpAndSettle();

    final settled = tester.widget<Opacity>(
      find.ancestor(of: find.text('Three'), matching: find.byType(Opacity)).first,
    );
    expect(settled.opacity, closeTo(1, 0.001));
  });

  testWidgets('replayKey restarts the cascade', (tester) async {
    var replay = 0;
    await tester.pumpWidget(
      gyHarness(
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyStaggeredList(
                  replayKey: replay,
                  children: const [Text('Alpha'), Text('Beta')],
                ),
                GyButton(
                  label: 'Replay',
                  onPressed: () => setState(() => replay++),
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay'));
    await tester.pump();
    final fading = tester.widget<Opacity>(
      find.ancestor(of: find.text('Alpha'), matching: find.byType(Opacity)).first,
    );
    expect(fading.opacity, lessThan(1));
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion shows children immediately', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyStaggeredList(
          children: [Text('Now'), Text('Here')],
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('Now'), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
  });
}
