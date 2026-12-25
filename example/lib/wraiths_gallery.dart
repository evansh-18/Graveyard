import 'dart:math' as math;

import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

class WraithsGalleryPage extends StatelessWidget {
  const WraithsGalleryPage({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    switch (index) {
      case 0:
        return const CounterDemo();
      case 1:
        return const PressableDemo();
      case 2:
        return const AnimatedButtonDemo();
      case 3:
        return const SegmentedDemo();
      case 4:
        return const SwitchDemo();
      case 5:
        return const ExpandableDemo();
      case 6:
        return const TiltDemo();
      case 7:
        return const ToastDemo();
      case 8:
        return const StaggeredDemo();
      case 9:
        return const SkeletonDemo();
      default:
        return const BorderBeamDemo();
    }
  }
}

class _DemoLabel extends StatelessWidget {
  const _DemoLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GyTheme.of(context).typography.overline,
    );
  }
}

class CounterDemo extends StatefulWidget {
  const CounterDemo({super.key});

  @override
  State<CounterDemo> createState() => _CounterDemoState();
}

class _CounterDemoState extends State<CounterDemo> {
  double _value = 1280;
  final _random = math.Random();

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Spring rolling counter'),
          const SizedBox(height: 18),
          GyAnimatedCounter(
            value: _value,
            prefix: r'$',
            fractionDigits: 0,
            style: theme.typography.display.copyWith(fontSize: 48),
          ),
          const SizedBox(height: 8),
          GyAnimatedCounter(
            value: _value / 10,
            suffix: ' XP',
            fractionDigits: 1,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            children: [
              GyButton(
                label: '+100',
                onPressed: () => setState(() => _value += 100),
              ),
              GyButton(
                label: 'Randomize',
                variant: GyButtonVariant.tonal,
                onPressed: () =>
                    setState(() => _value = _random.nextInt(9000) + 100),
              ),
              GyButton(
                label: 'Reset',
                variant: GyButtonVariant.outlined,
                onPressed: () => setState(() => _value = 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PressableDemo extends StatefulWidget {
  const PressableDemo({super.key});

  @override
  State<PressableDemo> createState() => _PressableDemoState();
}

class _PressableDemoState extends State<PressableDemo> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Hover and press a squircle'),
          const SizedBox(height: 18),
          GyPressable(
            onTap: () => setState(() => _taps++),
            child: GySquircleContainer(
              width: 220,
              height: 120,
              radius: 28,
              alignment: Alignment.center,
              child: Text('Taps · $_taps', style: theme.typography.title),
            ),
          ),
          const SizedBox(height: 24),
          GyPressable(
            enabled: false,
            onTap: () {},
            child: const GySquircleContainer(
              width: 220,
              height: 72,
              alignment: Alignment.center,
              child: Text('Disabled'),
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedButtonDemo extends StatefulWidget {
  const AnimatedButtonDemo({super.key});

  @override
  State<AnimatedButtonDemo> createState() => _AnimatedButtonDemoState();
}

class _AnimatedButtonDemoState extends State<AnimatedButtonDemo> {
  GyAnimatedButtonState _state = GyAnimatedButtonState.idle;

  Future<void> _cycle() async {
    setState(() => _state = GyAnimatedButtonState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() => _state = GyAnimatedButtonState.success);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() => _state = GyAnimatedButtonState.error);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() => _state = GyAnimatedButtonState.idle);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Idle · loading · success · error'),
          const SizedBox(height: 18),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              GyAnimatedButton(
                label: 'Save relic',
                state: _state,
                successLabel: 'Saved',
                errorLabel: 'Retry',
                onPressed: _cycle,
              ),
              GyAnimatedButton(
                label: 'Tonal',
                variant: GyButtonVariant.tonal,
                size: GyButtonSize.sm,
                state: _state,
                successLabel: 'Saved',
                errorLabel: 'Retry',
                onPressed: _cycle,
              ),
              GyAnimatedButton(
                label: 'Outlined',
                variant: GyButtonVariant.outlined,
                size: GyButtonSize.lg,
                state: _state,
                successLabel: 'Saved',
                errorLabel: 'Retry',
                onPressed: _cycle,
              ),
            ],
          ),
          const SizedBox(height: 20),
          GyButton(
            label: 'Cycle states',
            variant: GyButtonVariant.text,
            onPressed: _cycle,
          ),
        ],
      ),
    );
  }
}

class SegmentedDemo extends StatefulWidget {
  const SegmentedDemo({super.key});

  @override
  State<SegmentedDemo> createState() => _SegmentedDemoState();
}

class _SegmentedDemoState extends State<SegmentedDemo> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Spring thumb'),
          const SizedBox(height: 18),
          SizedBox(
            width: 420,
            child: GySegmentedControl<String>(
              value: _range,
              onChanged: (value) => setState(() => _range = value),
              segments: const [
                GySegment(
                  value: 'day',
                  label: 'Day',
                  icon: Icons.wb_sunny_outlined,
                ),
                GySegment(value: 'week', label: 'Week'),
                GySegment(value: 'month', label: 'Month'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Selected · $_range'),
        ],
      ),
    );
  }
}

class SwitchDemo extends StatefulWidget {
  const SwitchDemo({super.key});

  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool _on = true;
  bool _quiet = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Spectral toggle'),
          const SizedBox(height: 18),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GySpringSwitch(
                value: _on,
                onChanged: (value) => setState(() => _on = value),
              ),
              const SizedBox(width: 16),
              Text(_on ? 'Haunting on' : 'Haunting off'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GySpringSwitch(
                value: _quiet,
                enabled: false,
                onChanged: (value) => setState(() => _quiet = value),
              ),
              const SizedBox(width: 16),
              const Text('Disabled'),
            ],
          ),
        ],
      ),
    );
  }
}

class ExpandableDemo extends StatelessWidget {
  const ExpandableDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DemoLabel('Grouped accordion'),
            const SizedBox(height: 18),
            GyExpandable(
              grouped: true,
              initiallyExpanded: true,
              title: 'Burial rites',
              subtitle: 'Spring height and fading copy',
              child: Text(
                'Each section springs open, the chevron turns, and the body fades in without a hard cut.',
                style: GyTheme.of(context).typography.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            const GyExpandable(
              grouped: true,
              title: 'Night watch',
              child: Text('A second grouped section.'),
            ),
          ],
        ),
      ),
    );
  }
}

class TiltDemo extends StatelessWidget {
  const TiltDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Pointer tilt and spotlight'),
          const SizedBox(height: 18),
          GyTiltCard(
            width: 280,
            height: 180,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wraith card', style: theme.typography.title),
                const SizedBox(height: 8),
                Text(
                  'Move the pointer across the squircle. The card tilts, then springs home.',
                  style: theme.typography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ToastDemo extends StatelessWidget {
  const ToastDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Dynamic island toasts'),
          const SizedBox(height: 18),
          const GyDynamicToast(
            title: 'Inline preview',
            subtitle: 'Springs open from a compact icon',
            tone: GyTone.accent,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              GyButton(
                label: 'Accent toast',
                onPressed: () => GyDynamicToast.show(
                  context,
                  title: 'Relic archived',
                  subtitle: 'The vault accepted the entry.',
                ),
              ),
              GyButton(
                label: 'Success',
                variant: GyButtonVariant.tonal,
                onPressed: () => GyToastOverlay.show(
                  context,
                  title: 'Saved',
                  tone: GyTone.success,
                  actionLabel: 'Undo',
                ),
              ),
              GyButton(
                label: 'Warning',
                variant: GyButtonVariant.outlined,
                onPressed: () => GyDynamicToast.show(
                  context,
                  title: 'Low lantern oil',
                  tone: GyTone.warning,
                ),
              ),
              GyButton(
                label: 'Error',
                variant: GyButtonVariant.text,
                onPressed: () => GyDynamicToast.show(
                  context,
                  title: 'Seal broken',
                  tone: GyTone.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo> {
  int _replay = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DemoLabel('Spring cascade'),
            const SizedBox(height: 18),
            GyStaggeredList(
              replayKey: _replay,
              children: [
                for (final label in ['Lantern', 'Key', 'Mask', 'Bell'])
                  GySquircleContainer(
                    padding: const EdgeInsets.all(16),
                    child: Text(label),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            GyButton(
              label: 'Replay',
              onPressed: () => setState(() => _replay++),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonDemo extends StatefulWidget {
  const SkeletonDemo({super.key});

  @override
  State<SkeletonDemo> createState() => _SkeletonDemoState();
}

class _SkeletonDemoState extends State<SkeletonDemo> {
  bool _loading = true;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DemoLabel('Shimmer, then content'),
          const SizedBox(height: 18),
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GySkeleton(
                  isLoading: _loading,
                  width: 280,
                  height: 22,
                  child: Text(
                    'Graveyard ledger',
                    style: theme.typography.title,
                  ),
                ),
                const SizedBox(height: 10),
                GySkeleton(
                  isLoading: _loading,
                  width: 220,
                  height: 14,
                  child: Text(
                    'Twelve relics catalogued tonight.',
                    style: theme.typography.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GyDotsLoader(),
              SizedBox(width: 20),
              GyPulseLoader(),
              SizedBox(width: 20),
              GyRingLoader(),
            ],
          ),
          const SizedBox(height: 20),
          GyButton(
            label: _loading ? 'Finish loading' : 'Reload',
            onPressed: () => setState(() => _loading = !_loading),
          ),
        ],
      ),
    );
  }
}

class BorderBeamDemo extends StatefulWidget {
  const BorderBeamDemo({super.key});

  @override
  State<BorderBeamDemo> createState() => _BorderBeamDemoState();
}

class _BorderBeamDemoState extends State<BorderBeamDemo> {
  GyBorderBeamType _type = GyBorderBeamType.rotate;
  GyBorderBeamColor _palette = GyBorderBeamColor.spectral;
  bool _active = true;
  double _glow = 1;
  double _stroke = 1.5;
  double _radius = 30;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DemoLabel('Squircle glow · rotate, line, pulse'),
            const SizedBox(height: 18),
            GyBorderBeam(
              type: _type,
              colorVariant: _palette,
              active: _active,
              glowIntensity: _glow,
              strokeWidth: _stroke,
              radius: _radius,
              width: 320,
              pulseOutside: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Border beam', style: theme.typography.title),
                  const SizedBox(height: 8),
                  Text(
                    'The beam follows the same continuous squircle as the stone surface.',
                    style: theme.typography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final type in GyBorderBeamType.values)
                  GyChip(
                    label: type.name[0].toUpperCase() + type.name.substring(1),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final palette in GyBorderBeamColor.values)
                  GyChip(
                    label: palette.name[0].toUpperCase() +
                        palette.name.substring(1),
                    selected: _palette == palette,
                    onSelected: (_) => setState(() => _palette = palette),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GySpringSwitch(
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                ),
                const SizedBox(width: 12),
                Text(_active ? 'Beam on' : 'Beam off'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 320,
              child: Column(
                children: [
                  _slider('Glow', _glow, 0.2, 1, (v) => setState(() => _glow = v)),
                  _slider(
                    'Stroke',
                    _stroke,
                    1,
                    4,
                    (v) => setState(() => _stroke = v),
                  ),
                  _slider(
                    'Radius',
                    _radius,
                    12,
                    34,
                    (v) => setState(() => _radius = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(width: 64, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
