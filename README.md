# Graveyard UI

Dark-first Flutter design system with continuous iPhone-style squircles.

The first category is **Relics**: ten static interface components with the Graveyard visual identity — canvas `#0B0C0F`, spectral violet `#8B7CFF`, and true superellipse corners via `RoundedSuperellipseBorder`.

## Relics

| Component | Role |
| --- | --- |
| `GySquircleContainer` | Parent surface for any child |
| `GyButton` | Filled, tonal, outlined, and text actions |
| `GyIconButton` | Squircle or circular icon actions |
| `GyCard` | Header, body, and footer content surface |
| `GyTextField` | Labelled input with helper, error, and counter |
| `GyBadge` | Counts, dots, and semantic status labels |
| `GyAvatar` | Portrait, initials, or icon fallback |
| `GyChip` | Filters and choices |
| `GyDivider` | Hairlines, labels, and vertical rules |
| `GyListTile` | Rows grouped in `GyListGroup` |

## Install

```yaml
dependencies:
  graveyard:
    git:
      url: https://github.com/evansh-18/Graveyard.git
```

Requires Flutter 3.32 or newer. Relics uses Flutter's official `material_ui` library for Material primitives such as `InkWell`, `TextField`, and icons.

## Quick start

```dart
import 'package:material_ui/material_ui.dart';
import 'package:graveyard/graveyard.dart';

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

Import `package:graveyard/relics.dart` if you only want the Relics widgets.

## Foundation

`GyTheme` / `GyThemeData` expose token classes for color, spacing, radii, typography, and motion. Relics read those tokens, so a host app can restyle the kit from one place.

## Example

```bash
cd example
flutter run
```

The gallery walks through every Relics component and variant.

## Roadmap

1. **Relics** — static components (this release)
2. Motion — transitions, press, and shared-element movement
3. Overlays — sheets, dialogs, menus, and toasts
4. Navigation — bars, rails, and tabs
5. Data display — tables, stats, and charts

## License

MIT © 2026 Devansh Indoriya
