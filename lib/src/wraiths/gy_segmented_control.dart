import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Size tokens for [GySegmentedControl].
enum GySegmentedSize { sm, md, lg }

/// One option in a [GySegmentedControl].
class GySegment<T> {
  const GySegment({required this.value, required this.label, this.icon});

  /// Value reported when this segment is selected.
  final T value;

  /// Visible label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

/// Squircle pill switcher whose thumb glides between segments on a spring.
class GySegmentedControl<T> extends StatefulWidget {
  const GySegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    this.onChanged,
    this.size = GySegmentedSize.md,
    this.spring = GySprings.snappy,
    this.enabled = true,
  });

  /// Options shown in the control. At least two are expected.
  final List<GySegment<T>> segments;

  /// Currently selected value.
  final T value;

  /// Called when the user selects a segment.
  final ValueChanged<T>? onChanged;

  /// Size token.
  final GySegmentedSize size;

  /// Spring used to glide the thumb.
  final SpringDescription spring;

  /// When false, selection is ignored.
  final bool enabled;

  @override
  State<GySegmentedControl<T>> createState() => _GySegmentedControlState<T>();
}

class _GySegmentedControlState<T> extends State<GySegmentedControl<T>>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;

  int get _index {
    final index = widget.segments.indexWhere(
      (segment) => segment.value == widget.value,
    );
    return index < 0 ? 0 : index;
  }

  double get _height {
    switch (widget.size) {
      case GySegmentedSize.sm:
        return 32;
      case GySegmentedSize.md:
        return 40;
      case GySegmentedSize.lg:
        return 48;
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case GySegmentedSize.sm:
        return 12.5;
      case GySegmentedSize.md:
        return 13.5;
      case GySegmentedSize.lg:
        return 15;
    }
  }

  double get _radius {
    switch (widget.size) {
      case GySegmentedSize.sm:
        return GyRadii.sm;
      case GySegmentedSize.md:
        return GyRadii.md;
      case GySegmentedSize.lg:
        return GyRadii.lg;
    }
  }

  @override
  void initState() {
    super.initState();
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: _index.toDouble(),
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GySegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driver.spring = widget.spring;
    if (oldWidget.value != widget.value ||
        oldWidget.segments.length != widget.segments.length) {
      _driver.animateTo(
        _index.toDouble(),
        reduceMotion: gyReduceMotionOf(context),
      );
    }
  }

  @override
  void dispose() {
    _driver.controller.removeListener(_tick);
    _driver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final count = widget.segments.length;
    final enabled = widget.enabled && widget.onChanged != null;

    return Semantics(
      container: true,
      child: gyClipSquircle(
        radius: _radius,
        child: ColoredBox(
          color: colors.surface,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: gySquircleBorder(
                radius: _radius,
                side: BorderSide(color: colors.hairline),
              ),
            ),
            child: SizedBox(
              height: _height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : count * 96.0;
                  final segmentWidth = width / count;
                  final thumbX = _driver.value * segmentWidth;

                  return Stack(
                    children: [
                      Positioned(
                        left: thumbX + 3,
                        top: 3,
                        bottom: 3,
                        width: segmentWidth - 6,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: colors.accentTint,
                            shape: gySquircleBorder(
                              radius: _radius - 4,
                              side: BorderSide(color: colors.accentBorder),
                            ),
                            shadows: [
                              BoxShadow(
                                color: colors.accent.withValues(alpha: 0.22),
                                blurRadius: 16,
                                spreadRadius: -6,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < count; i++)
                            Expanded(
                              child: _SegmentButton<T>(
                                segment: widget.segments[i],
                                selected:
                                    widget.segments[i].value == widget.value,
                                enabled: enabled,
                                fontSize: _fontSize,
                                onTap: () =>
                                    widget.onChanged!(widget.segments[i].value),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.enabled,
    required this.fontSize,
    required this.onTap,
  });

  final GySegment<T> segment;
  final bool selected;
  final bool enabled;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final color = !enabled
        ? colors.disabledText
        : selected
        ? colors.accentLight
        : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: segment.label,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (segment.icon != null) ...[
                  Icon(segment.icon, size: fontSize + 2, color: color),
                  const SizedBox(width: 6),
                ],
                Text(
                  segment.label,
                  style: theme.typography
                      .button(fontSize)
                      .copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
