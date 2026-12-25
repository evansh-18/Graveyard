import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

GyPortalRoute<void> _routeFor(GyPortalKind kind, {Object? origin}) {
  final WidgetBuilder builder = (context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Detail'),
        ),
      ),
    );
  };

  switch (kind) {
    case GyPortalKind.liquidRipple:
      return GyPortalRoute.liquidRipple(builder: builder, origin: origin);
    case GyPortalKind.circularInk:
      return GyPortalRoute.circularInk(builder: builder, origin: origin);
    case GyPortalKind.burnDissolve:
      return GyPortalRoute.burnDissolve(builder: builder, origin: origin);
    case GyPortalKind.pixelateMorph:
      return GyPortalRoute.pixelateMorph(builder: builder);
    case GyPortalKind.genie:
      return GyPortalRoute.genie(builder: builder, origin: origin);
    case GyPortalKind.liquidMetaball:
      return GyPortalRoute.liquidMetaball(builder: builder, origin: origin);
    case GyPortalKind.pageCurl:
      return GyPortalRoute.pageCurl(builder: builder);
    case GyPortalKind.particleDisintegration:
      return GyPortalRoute.particleDisintegration(
        builder: builder,
        origin: origin,
      );
    case GyPortalKind.glassLensSweep:
      return GyPortalRoute.glassLensSweep(builder: builder);
    case GyPortalKind.sharedHeroBlur:
      return GyPortalRoute.sharedHeroBlur(builder: builder, origin: origin);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final kind in GyPortalKind.values) {
    testWidgets('${kind.name} route pushes and pops', (tester) async {
      await tester.pumpWidget(
        gyPortalHarness(
          Builder(
            builder: (context) {
              return Center(
                child: GyButton(
                  label: 'Open',
                  onPressed: () {
                    Navigator.of(context).push(
                      _routeFor(
                        kind,
                        origin: const Offset(40, 80),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.byType(GyPortalTransition), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);

      await tester.tap(find.text('Detail'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Detail'), findsNothing);
    });

    testWidgets('${kind.name} route cross-fades when animations are disabled',
        (tester) async {
      await tester.pumpWidget(
        gyPortalHarness(
          Builder(
            builder: (context) {
              return Center(
                child: GyButton(
                  label: 'Open',
                  onPressed: () {
                    Navigator.of(context).push(_routeFor(kind));
                  },
                ),
              );
            },
          ),
          disableAnimations: true,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('Detail'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);
    });
  }

  testWidgets('named route constructors keep origin and duration', (tester) async {
    final route = GyPortalRoute<void>.circularInk(
      builder: (_) => const SizedBox(),
      origin: Alignment.bottomRight,
      duration: const Duration(milliseconds: 500),
      reverseDuration: const Duration(milliseconds: 320),
      color: const Color(0xFF8B7CFF),
    );
    expect(route.kind, GyPortalKind.circularInk);
    expect(route.origin, Alignment.bottomRight);
    expect(route.transitionDuration, const Duration(milliseconds: 500));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 320));
    expect(route.color, const Color(0xFF8B7CFF));
  });
}
