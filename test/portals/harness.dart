import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

Widget gyPortalHarness(
  Widget child, {
  bool disableAnimations = false,
}) {
  final data = GyThemeData.dark();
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
        body: child,
      ),
    ),
  );
}

Widget gyPortalPane(String label, Color color) {
  return ColoredBox(
    color: color,
    child: Center(child: Text(label)),
  );
}
