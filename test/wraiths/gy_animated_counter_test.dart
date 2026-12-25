import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  test('formats thousands separators and fraction digits', () {
    expect(gyFormatCounter(1280), '1,280');
    expect(gyFormatCounter(12.5, fractionDigits: 1), '12.5');
    expect(
      gyFormatCounter(1000.25, fractionDigits: 2, thousandsSeparator: ' '),
      '1 000.25',
    );
  });

  testWidgets('rolls from the start value to the target on mount',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      gyHarness(
        const GyAnimatedCounter(
          value: 1280,
          prefix: r'$',
          suffix: ' XP',
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GyAnimatedCounter), findsOneWidget);
    expect(find.text(r'$'), findsOneWidget);
    expect(find.text(' XP'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(r'$1,280 XP'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('animates when the value changes', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      gyHarness(const GyAnimatedCounter(value: 10, animateOnMount: false)),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      gyHarness(const GyAnimatedCounter(value: 42, animateOnMount: false)),
    );
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('42'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('jumps to the end value when animations are disabled',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      gyHarness(
        const GyAnimatedCounter(value: 99),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('99'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('applies tabular figures to custom styles', (tester) async {
    await tester.pumpWidget(
      gyHarness(
        const GyAnimatedCounter(
          value: 7,
          animateOnMount: false,
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('7').first);
    expect(
      text.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });
}
