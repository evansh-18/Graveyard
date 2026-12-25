import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

Widget gyHarness(
  Widget child, {
  GyThemeData? theme,
  bool disableAnimations = false,
}) {
  final data = theme ?? GyThemeData.dark();
  return GyTheme(
    data: data,
    child: MaterialApp(
      theme: data.toThemeData(),
      builder: (context, navigator) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
          ),
          child: navigator!,
        );
      },
      home: Scaffold(
        backgroundColor: data.colors.canvas,
        body: Center(child: child),
      ),
    ),
  );
}

Future<void> gyPumpSettled(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pumpAndSettle();
}
