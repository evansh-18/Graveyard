import 'package:material_ui/material_ui.dart';

import 'gy_portal_kind.dart';
import 'gy_portal_transition.dart';

/// Inline portal switcher for local child views, cards, tabs, or sheets.
///
/// Give each child a unique [Key] so the switcher can detect view changes.
/// When [MediaQuery.disableAnimationsOf] is true, views cross-fade.
class GyPortalSwitcher extends StatefulWidget {
  const GyPortalSwitcher({
    super.key,
    required this.child,
    this.kind = GyPortalKind.liquidRipple,
    this.origin,
    this.duration,
    this.reverseDuration,
    this.curve,
    this.color,
    this.radius,
    this.direction = const Offset(-1, 0),
  });

  /// Current view. Change the child's [Key] to trigger a transition.
  final Widget child;

  /// Transition family.
  final GyPortalKind kind;

  /// Origin as [Alignment], [Offset], [Rect], or [GyPortalOrigin].
  final Object? origin;

  /// Forward duration. Defaults to [GyPortalDefaults.duration].
  final Duration? duration;

  /// Reverse duration. Defaults to [duration].
  final Duration? reverseDuration;

  /// Progress curve. Defaults to the kind's Graveyard spring curve.
  final Curve? curve;

  /// Accent colour for ember, ink, and glass edges.
  final Color? color;

  /// Squircle radius for hero and metaball morphs.
  final double? radius;

  /// Sweep / curl direction.
  final Offset direction;

  @override
  State<GyPortalSwitcher> createState() => _GyPortalSwitcherState();
}

class _GyPortalSwitcherState extends State<GyPortalSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Widget? _outgoing;
  Widget? _incoming;

  Duration get _duration => widget.duration ?? GyPortalDefaults.duration;

  Curve get _curve =>
      widget.curve ?? GyPortalDefaults.curveFor(widget.kind, duration: _duration);

  @override
  void initState() {
    super.initState();
    _incoming = widget.child;
    _controller = AnimationController(
      vsync: this,
      duration: _duration,
      reverseDuration: widget.reverseDuration ?? _duration,
      value: 1,
    )..addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(GyPortalSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = _duration;
    _controller.reverseDuration = widget.reverseDuration ?? _duration;
    if (!Widget.canUpdate(oldWidget.child, widget.child)) {
      _outgoing = _incoming;
      _incoming = widget.child;
      _controller.forward(from: 0);
    } else {
      _incoming = widget.child;
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _outgoing != null) {
      setState(() => _outgoing = null);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incoming = _incoming ?? widget.child;
    if (_outgoing == null) {
      return incoming;
    }
    return GyPortalTransition(
      kind: widget.kind,
      animation: _controller,
      outgoing: _outgoing,
      origin: widget.origin,
      color: widget.color,
      radius: widget.radius,
      curve: _curve,
      direction: widget.direction,
      child: incoming,
    );
  }
}
