import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:graveyard_example/main.dart';
import 'package:material_ui/material_ui.dart';

const _capture = bool.fromEnvironment('CAPTURE_SCREENSHOTS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture pub.dev screenshots', (tester) async {
    if (!_capture) {
      return;
    }

    await _loadFonts();

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: boundaryKey, child: const _ScreenshotGalleryApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Button').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _save(tester, boundaryKey, '../screenshots/relics.png');

    await tester.tap(find.text('Wraiths'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _save(tester, boundaryKey, '../screenshots/wraiths.png');

    await tester.tap(find.text('Border Beam').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _save(tester, boundaryKey, '../screenshots/border-beam.png');
  });
}

class _ScreenshotGalleryApp extends StatelessWidget {
  const _ScreenshotGalleryApp();

  @override
  Widget build(BuildContext context) {
    final theme = GyThemeData.dark(fontFamily: 'Roboto');
    return GyTheme(
      data: theme,
      child: MaterialApp(
        title: 'Graveyard UI',
        debugShowCheckedModeBanner: false,
        theme: theme.toThemeData(),
        home: const GalleryHome(),
      ),
    );
  }
}

Future<void> _loadFonts() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? '/Users/devansh/develop/flutter';
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  ByteData bytes(String file) =>
      ByteData.sublistView(File('$fonts/$file').readAsBytesSync());

  final roboto = FontLoader('Roboto')
    ..addFont(Future.value(bytes('Roboto-Regular.ttf')))
    ..addFont(Future.value(bytes('Roboto-Medium.ttf')))
    ..addFont(Future.value(bytes('Roboto-Bold.ttf')));
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(bytes('MaterialIcons-Regular.otf')));
  await roboto.load();
  await icons.load();
}

Future<void> _save(WidgetTester tester, GlobalKey key, String path) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}
