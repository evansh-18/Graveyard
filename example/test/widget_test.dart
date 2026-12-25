import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard_example/main.dart';

void main() {
  testWidgets('gallery opens and every Relics page renders', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GraveyardGalleryApp());
    expect(find.text('Squircle Container'), findsWidgets);
    expect(find.text('GySquircleContainer'), findsOneWidget);

    const pages = <String, String>{
      'Button': 'Get started',
      'Icon Button': 'TOOLBAR EXAMPLE',
      'Card': 'Standard card',
      'Text Field': 'you@example.com',
      'Badge': 'Active',
      'Avatar': 'STACKED GROUP',
      'Chip': 'Favourites',
      'Divider': 'HORIZONTAL HAIRLINE',
      'List Tile': 'Devansh Indoriya',
    };

    for (final entry in pages.entries) {
      await tester.tap(find.text(entry.key).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(entry.value), findsWidgets);
    }
  });

  testWidgets('gallery opens every Wraiths page', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GraveyardGalleryApp());
    await tester.tap(find.text('Wraiths'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('GyAnimatedCounter'), findsOneWidget);

    const pages = <String, String>{
      'Pressable': 'GyPressable',
      'Animated Button': 'GyAnimatedButton',
      'Segmented Control': 'GySegmentedControl',
      'Spring Switch': 'GySpringSwitch',
      'Expandable': 'GyExpandable',
      'Tilt Card': 'GyTiltCard',
      'Dynamic Toast': 'GyDynamicToast',
      'Staggered List': 'GyStaggeredList',
      'Skeleton & Loaders': 'GySkeleton',
      'Border Beam': 'GyBorderBeam',
    };

    for (final entry in pages.entries) {
      await tester.tap(find.text(entry.key).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(entry.value), findsWidgets);
    }
  });

  testWidgets('gallery opens every Portals page', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GraveyardGalleryApp());
    await tester.tap(find.text('Portals'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('GyLiquidRippleTransition'), findsOneWidget);

    const pages = <String, String>{
      'Circular Ink': 'GyCircularInkTransition',
      'Burn Dissolve': 'GyBurnDissolveTransition',
      'Pixelate Morph': 'GyPixelateMorphTransition',
      'Genie': 'GyGenieTransition',
      'Liquid Metaball': 'GyLiquidMetaballTransition',
      'Page Curl': 'GyPageCurlTransition',
      'Particle Disintegration': 'GyParticleDisintegrationTransition',
      'Glass Lens Sweep': 'GyGlassLensSweepTransition',
      'Shared Hero Blur': 'GySharedHeroBlurTransition',
    };

    for (final entry in pages.entries) {
      await tester.tap(find.text(entry.key).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(entry.value), findsWidgets);
    }
  });
}
