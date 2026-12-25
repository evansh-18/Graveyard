import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpBeam(
    WidgetTester tester,
    GyBorderBeam beam, {
    bool disableAnimations = false,
  }) async {
    await tester.pumpWidget(
      gyHarness(beam, disableAnimations: disableAnimations),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('rotate beam wraps a squircle container', (tester) async {
    await pumpBeam(
      tester,
      const GyBorderBeam(
        width: 220,
        height: 120,
        child: Text('Rotate'),
      ),
    );
    expect(find.text('Rotate'), findsOneWidget);
    expect(find.byType(GyBorderBeam), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byType(ClipRSuperellipse), findsWidgets);
  });

  testWidgets('line beam wraps a squircle container', (tester) async {
    await pumpBeam(
      tester,
      const GyBorderBeam(
        type: GyBorderBeamType.line,
        width: 220,
        height: 72,
        child: Text('Line'),
      ),
    );
    expect(find.text('Line'), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);
  });

  testWidgets('pulse beam wraps a squircle container', (tester) async {
    await pumpBeam(
      tester,
      const GyBorderBeam(
        type: GyBorderBeamType.pulse,
        width: 180,
        height: 96,
        child: Text('Pulse'),
      ),
    );
    expect(find.text('Pulse'), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);
  });

  testWidgets('custom props reach the squircle and beam', (tester) async {
    const accent = Color(0xFF00FFAA);
    await pumpBeam(
      tester,
      const GyBorderBeam(
        color: accent,
        strokeWidth: 2.5,
        glowIntensity: 0.6,
        duration: Duration(milliseconds: 1400),
        radius: 18,
        width: 200,
        height: 88,
        padding: EdgeInsets.all(12),
        surfaceColor: Color(0xFF1C1F26),
        child: Text('Custom'),
      ),
    );
    expect(find.text('Custom'), findsOneWidget);
    final container = tester.widget<GySquircleContainer>(
      find.byType(GySquircleContainer),
    );
    expect(container.radius, 18);
    expect(container.width, 200);
    expect(container.height, 88);
    expect(container.color, const Color(0xFF1C1F26));
    final beam = tester.widget<GyBorderBeam>(find.byType(GyBorderBeam));
    expect(beam.strokeWidth, 2.5);
    expect(beam.glowIntensity, 0.6);
    expect(beam.duration, const Duration(milliseconds: 1400));
    expect(beam.color, accent);
  });

  testWidgets('reduced motion keeps a still squircle beam', (tester) async {
    await pumpBeam(
      tester,
      const GyBorderBeam(
        width: 180,
        height: 96,
        child: Text('Still'),
      ),
      disableAnimations: true,
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Still'), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inactive beam still shows the squircle child', (tester) async {
    await pumpBeam(
      tester,
      const GyBorderBeam(
        active: false,
        width: 160,
        height: 80,
        child: Text('Idle'),
      ),
    );
    expect(find.text('Idle'), findsOneWidget);
    expect(find.byType(GySquircleContainer), findsOneWidget);
  });
}
