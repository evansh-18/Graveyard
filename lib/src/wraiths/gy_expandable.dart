import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Spring-driven accordion section with a rotating chevron and fading body.
class GyExpandable extends StatefulWidget {
  const GyExpandable({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpandedChanged,
    this.grouped = false,
    this.spring = GySprings.gentle,
    this.leading,
  });

  /// Header title.
  final String title;

  /// Optional header subtitle.
  final String? subtitle;

  /// Body revealed when expanded.
  final Widget child;

  /// Initial expansion when [expanded] is null.
  final bool initiallyExpanded;

  /// Controlled expansion. When null, the widget manages its own state.
  final bool? expanded;

  /// Called when the header is tapped.
  final ValueChanged<bool>? onExpandedChanged;

  /// When true, paints a grouped surface with hairline borders.
  final bool grouped;

  /// Spring used for height, fade, and chevron rotation.
  final SpringDescription spring;

  /// Optional leading widget in the header.
  final Widget? leading;

  @override
  State<GyExpandable> createState() => _GyExpandableState();
}

class _GyExpandableState extends State<GyExpandable>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;
  late bool _internalExpanded;

  bool get _expanded => widget.expanded ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = widget.expanded ?? widget.initiallyExpanded;
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: _internalExpanded ? 1 : 0,
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GyExpandable oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driver.spring = widget.spring;
    if (widget.expanded != null && widget.expanded != oldWidget.expanded) {
      _internalExpanded = widget.expanded!;
      _driver.animateTo(
        widget.expanded! ? 1 : 0,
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

  void _toggle() {
    final next = !_expanded;
    if (widget.expanded == null) {
      setState(() => _internalExpanded = next);
    }
    widget.onExpandedChanged?.call(next);
    _driver.animateTo(next ? 1 : 0, reduceMotion: gyReduceMotionOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final t = _driver.value.clamp(0.0, 1.0);

    final header = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          child: Row(
            children: [
              if (widget.leading != null) ...[
                widget.leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: theme.typography.titleSmall),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(widget.subtitle!, style: theme.typography.helper),
                    ],
                  ],
                ),
              ),
              Transform.rotate(
                angle: t * math.pi,
                child: Icon(Icons.expand_more, color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );

    final body = ClipRect(
      child: Align(
        alignment: Alignment.topLeft,
        heightFactor: t,
        child: Opacity(
          opacity: t,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(alignment: Alignment.centerLeft, child: widget.child),
          ),
        ),
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [header, body],
    );

    if (!widget.grouped) {
      return content;
    }

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surface,
        shape: gySquircleBorder(
          radius: GyRadii.listGroup,
          side: BorderSide(color: colors.hairline),
        ),
      ),
      child: gyClipSquircle(radius: GyRadii.listGroup, child: content),
    );
  }
}
