import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('all ten transition widgets paint a mid-flight frame',
      (tester) async {
    final controller = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 400),
    );
    addTearDown(controller.dispose);
    controller.value = 0.45;

    final outgoing = gyPortalPane('From', const Color(0xFF14161B));
    final incoming = gyPortalPane('To', const Color(0xFF1C1F26));

    final widgets = <Widget>[
      GyLiquidRippleTransition(
        animation: controller,
        outgoing: outgoing,
        origin: Alignment.center,
        child: incoming,
      ),
      GyCircularInkTransition(
        animation: controller,
        outgoing: outgoing,
        origin: const Offset(20, 20),
        child: incoming,
      ),
      GyBurnDissolveTransition(
        animation: controller,
        outgoing: outgoing,
        child: incoming,
      ),
      GyPixelateMorphTransition(
        animation: controller,
        outgoing: outgoing,
        child: incoming,
      ),
      GyGenieTransition(
        animation: controller,
        outgoing: outgoing,
        origin: const Rect.fromLTWH(12, 12, 64, 40),
        child: incoming,
      ),
      GyLiquidMetaballTransition(
        animation: controller,
        outgoing: outgoing,
        origin: const Rect.fromLTWH(16, 18, 90, 36),
        child: incoming,
      ),
      GyPageCurlTransition(
        animation: controller,
        outgoing: outgoing,
        child: incoming,
      ),
      GyParticleDisintegrationTransition(
        animation: controller,
        outgoing: outgoing,
        origin: Alignment.bottomCenter,
        child: incoming,
      ),
      GyGlassLensSweepTransition(
        animation: controller,
        outgoing: outgoing,
        child: incoming,
      ),
      GySharedHeroBlurTransition(
        animation: controller,
        outgoing: outgoing,
        origin: const Rect.fromLTWH(24, 24, 120, 80),
        child: incoming,
      ),
    ];

    for (final widget in widgets) {
      await tester.pumpWidget(
        gyPortalHarness(SizedBox.expand(child: widget)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(GyPortalTransition), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  test('origin helper accepts alignment, offset, and rect', () {
    expect(
      GyPortalOrigin.maybeFrom(Alignment.topLeft),
      isA<GyPortalOrigin>(),
    );
    expect(
      GyPortalOrigin.maybeFrom(const Offset(8, 9))!.resolveOffset(
        const Size(100, 100),
      ),
      const Offset(8, 9),
    );
    expect(
      GyPortalOrigin.maybeFrom(const Rect.fromLTWH(1, 2, 3, 4))!.resolveRect(
        const Size(100, 100),
      ),
      const Rect.fromLTWH(1, 2, 3, 4),
    );
  });

  testWidgets('precache portals completes even if a shader is missing',
      (tester) async {
    await gyPrecachePortals();
    expect(GyPortalAssets.program(GyPortalKind.liquidRipple), isNotNull);
  });
}
