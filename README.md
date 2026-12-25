# Graveyard UI

[![pub package](https://img.shields.io/pub/v/graveyard.svg)](https://pub.dev/packages/graveyard)
[![likes](https://img.shields.io/pub/likes/graveyard)](https://pub.dev/packages/graveyard/score)
[![popularity](https://img.shields.io/pub/points/graveyard)](https://pub.dev/packages/graveyard/score)

Dark-first Flutter design system with continuous iPhone-style squircles.

![Relics gallery](https://raw.githubusercontent.com/evansh-18/Graveyard/main/screenshots/relics.png)

**Relics** are the static interface components. **Wraiths** are the spring-driven animated counterparts. Both share the Graveyard visual identity — Crimson canvas `#0A0A0A`, Oxblood surfaces and accent `#9B2226`, and true superellipse corners via `RoundedSuperellipseBorder`.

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

## Wraiths

| Component | Role |
| --- | --- |
| `GyAnimatedCounter` | Spring rolling digits and numeric transitions |
| `GyPressable` | Spring scale, hover glow, and optional haptics |
| `GyAnimatedButton` | Press feedback with idle / loading / success / error morphs |
| `GySegmentedControl` | Squircle pill whose thumb glides on a spring |
| `GySpringSwitch` | Stretching thumb toggle with an oxblood track glow |
| `GyExpandable` | Accordion with spring height, fade, and chevron |
| `GyTiltCard` | 3D pointer tilt and accent border spotlight |
| `GyDynamicToast` | Dynamic-island banner with overlay helpers |
| `GyStaggeredList` | Cascading spring slide and fade |
| `GySkeleton` | Shimmer placeholder plus `GyDotsLoader`, `GyPulseLoader`, `GyRingLoader` |
| `GyBorderBeam` | Rotate, line, and pulse glowing border beams |

## Install

```yaml
dependencies:
  graveyard: ^0.3.0
```

```bash
flutter pub add graveyard
```

Requires Flutter 3.32 or newer. Relics and Wraiths use Flutter's official `material_ui` library for Material primitives such as `InkWell`, `TextField`, and icons.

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

Import `package:graveyard/relics.dart` or `package:graveyard/wraiths.dart` if you only want one category.

## Wraiths usage

```dart
GyAnimatedCounter(
  value: balance,
  prefix: r'$',
  fractionDigits: 2,
);

GyPressable(
  onTap: openVault,
  child: GySquircleContainer(child: Text('Open')),
);

GyAnimatedButton(
  label: 'Save',
  state: saveState,
  onPressed: save,
);

GySegmentedControl<String>(
  value: range,
  onChanged: (value) => setState(() => range = value),
  segments: const [
    GySegment(value: 'day', label: 'Day'),
    GySegment(value: 'week', label: 'Week'),
  ],
);

GySpringSwitch(
  value: haunting,
  onChanged: (value) => setState(() => haunting = value),
);

GyDynamicToast.show(
  context,
  title: 'Relic archived',
  tone: GyTone.success,
);

GyBorderBeam(
  type: GyBorderBeamType.rotate, // line, pulse
  child: Text('Vault sealed'),
);
```

Wraiths default to `GySprings.snappy`, `bouncy`, `gentle`, or `stiff`. Pass a custom `SpringDescription` to override. When `MediaQuery.disableAnimationsOf(context)` is true, motion jumps to the end state and loaders render a static frame. `GyBorderBeam` freezes travelling beams to a still rounded outline.

`GyBorderBeam` uses the same shaders, spec, layer math, and painter as the original `border_beam` project. Call `GyBorderBeam.precache()` before `runApp`. See `LICENSE_THIRD_PARTY` for the BorderBeamKit MIT notice.

## Foundation

`GyTheme` / `GyThemeData` expose token classes for color, spacing, radii, typography, motion, and springs. Relics and Wraiths read those tokens, so a host app can restyle the kit from one place.

## Example

```bash
cd example
flutter run
```

The gallery walks through every Relics and Wraiths component and variant.

## Roadmap

1. **Relics** — static components
2. **Wraiths** — spring motion, press, counters, toasts, loaders, and border beams (this release)
3. Overlays — sheets, dialogs, and menus
4. Navigation — bars, rails, and tabs
5. Data display — tables, stats, and charts

## License

MIT © 2026 Devansh Indoriya

Border beam shaders, spec, and layer math are adapted from BorderBeamKit
(Jakub Antalik, MIT). See `LICENSE_THIRD_PARTY`.
