# Graveyard UI example

The gallery in [`lib/main.dart`](lib/main.dart) walks through every Relics and
Wraiths component.

```dart
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final theme = GyThemeData.dark();
  runApp(
    GyTheme(
      data: theme,
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(
          body: Center(
            child: GyButton(
              label: 'Get started',
              onPressed: () {},
            ),
          ),
        ),
      ),
    ),
  );
}
```

Run the gallery from this directory:

```bash
flutter run
```
