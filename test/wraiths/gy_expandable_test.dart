import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('expands and collapses with a spring height transition',
      (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const SizedBox(
          width: 320,
          child: GyExpandable(
            title: 'Details',
            subtitle: 'Tap to reveal',
            grouped: true,
            child: Text('Hidden relic'),
          ),
        ),
      ),
    );

    expect(find.text('Details'), findsOneWidget);
    final collapsed = tester.getSize(find.byType(GyExpandable)).height;

    await tester.tap(find.text('Details'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final mid = tester.getSize(find.byType(GyExpandable)).height;
    expect(mid, greaterThan(collapsed));

    await tester.pumpAndSettle();
    expect(find.text('Hidden relic'), findsOneWidget);
    final expanded = tester.getSize(find.byType(GyExpandable)).height;
    expect(expanded, greaterThan(collapsed));

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(GyExpandable)).height,
      closeTo(collapsed, 1),
    );
  });

  testWidgets('reduced motion expands immediately', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const SizedBox(
          width: 320,
          child: GyExpandable(
            title: 'Instant',
            child: Text('Visible'),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await tester.tap(find.text('Instant'));
    await tester.pump();
    expect(find.text('Visible'), findsOneWidget);
    expect(
      tester.getSize(find.byType(GyExpandable)).height,
      greaterThan(40),
    );
  });
}
