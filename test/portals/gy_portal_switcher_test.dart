import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const kinds = GyPortalKind.values;

  for (final kind in kinds) {
    testWidgets('${kind.name} switcher transitions between keyed children',
        (tester) async {
      var showB = false;
      await tester.pumpWidget(
        gyPortalHarness(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  TextButton(
                    onPressed: () => setState(() => showB = !showB),
                    child: const Text('Swap'),
                  ),
                  Expanded(
                    child: GyPortalSwitcher(
                      kind: kind,
                      origin: Alignment.topLeft,
                      duration: const Duration(milliseconds: 400),
                      child: showB
                          ? KeyedSubtree(
                              key: const ValueKey('b'),
                              child: gyPortalPane(
                                'Incoming',
                                const Color(0xFF1C1F26),
                              ),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('a'),
                              child: gyPortalPane(
                                'Outgoing',
                                const Color(0xFF14161B),
                              ),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Outgoing'), findsOneWidget);
      await tester.tap(find.text('Swap'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(GyPortalSwitcher), findsOneWidget);
      expect(find.byType(GyPortalTransition), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.text('Incoming'), findsOneWidget);
      expect(find.text('Outgoing'), findsNothing);
    });

    testWidgets('${kind.name} switcher honours reduced motion', (tester) async {
      var showB = false;
      await tester.pumpWidget(
        gyPortalHarness(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  TextButton(
                    onPressed: () => setState(() => showB = true),
                    child: const Text('Swap'),
                  ),
                  Expanded(
                    child: GyPortalSwitcher(
                      kind: kind,
                      duration: const Duration(milliseconds: 400),
                      child: showB
                          ? const KeyedSubtree(
                              key: ValueKey('b'),
                              child: Text('Incoming'),
                            )
                          : const KeyedSubtree(
                              key: ValueKey('a'),
                              child: Text('Outgoing'),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
          disableAnimations: true,
        ),
      );

      await tester.tap(find.text('Swap'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('Incoming'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('Incoming'), findsOneWidget);
    });
  }

  testWidgets('switcher origin accepts offset and rect anchors', (tester) async {
    var showB = false;
    await tester.pumpWidget(
      gyPortalHarness(
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => showB = true),
                  child: const Text('Swap'),
                ),
                Expanded(
                  child: GyPortalSwitcher(
                    origin: const Offset(24, 36),
                    child: showB
                        ? const KeyedSubtree(
                            key: ValueKey('b'),
                            child: Text('Rect next'),
                          )
                        : const KeyedSubtree(
                            key: ValueKey('a'),
                            child: Text('Rect start'),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Swap'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GyPortalTransition), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Rect next'), findsOneWidget);

    await tester.pumpWidget(
      gyPortalHarness(
        const GyPortalSwitcher(
          kind: GyPortalKind.sharedHeroBlur,
          origin: Rect.fromLTWH(12, 16, 80, 48),
          child: KeyedSubtree(
            key: ValueKey('hero'),
            child: Text('Hero card'),
          ),
        ),
      ),
    );
    expect(find.text('Hero card'), findsOneWidget);
  });
}
