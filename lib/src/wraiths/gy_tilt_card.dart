import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';
import '../relics/gy_squircle_container.dart';

/// Interactive squircle card that tilts in 3D toward the pointer and springs
/// back to rest, with an accent border spotlight.
class GyTiltCard extends StatefulWidget {
  const GyTiltCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.maxTilt = 0.12,
    this.spring = GySprings.snappy,
    this.radius,
    this.onTap,
  });

  /// Card content.
  final Widget child;

  /// Optional width.
  final double? width;

  /// Optional height.
  final double? height;

  /// Inner padding. Defaults to 22.
  final EdgeInsetsGeometry? padding;

  /// Maximum tilt in radians.
  final double maxTilt;

  /// Spring used to return to rest.
  final SpringDescription spring;

  /// Squircle radius. Defaults to the card token.
  final double? radius;

  /// Optional tap handler.
  final VoidCallback? onTap;

  @override
  State<GyTiltCard> createState() => _GyTiltCardState();
}

class _GyTiltCardState extends State<GyTiltCard> with TickerProviderStateMixin {
  late final GySpringDriver _rx;
  late final GySpringDriver _ry;
  Offset _spotlight = const Offset(0.5, 0.5);
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _rx = GySpringDriver(vsync: this, spring: widget.spring)
      ..controller.addListener(_tick);
    _ry = GySpringDriver(vsync: this, spring: widget.spring)
      ..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GyTiltCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rx.spring = widget.spring;
    _ry.spring = widget.spring;
  }

  @override
  void dispose() {
    _rx.controller.removeListener(_tick);
    _ry.controller.removeListener(_tick);
    _rx.dispose();
    _ry.dispose();
    super.dispose();
  }

  void _track(Offset local, Size size) {
    if (size.width == 0 || size.height == 0) {
      return;
    }
    final nx = (local.dx / size.width).clamp(0.0, 1.0);
    final ny = (local.dy / size.height).clamp(0.0, 1.0);
    _spotlight = Offset(nx, ny);
    _active = true;
    final reduce = gyReduceMotionOf(context);
    _ry.animateTo((nx - 0.5) * 2 * widget.maxTilt, reduceMotion: reduce);
    _rx.animateTo((0.5 - ny) * 2 * widget.maxTilt, reduceMotion: reduce);
  }

  void _rest() {
    _active = false;
    final reduce = gyReduceMotionOf(context);
    _rx.animateTo(0, reduceMotion: reduce);
    _ry.animateTo(0, reduceMotion: reduce);
    setState(() => _spotlight = const Offset(0.5, 0.5));
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final radius = widget.radius ?? GyRadii.card;

    return MouseRegion(
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) {
          return;
        }
        _track(event.localPosition, box.size);
      },
      onExit: (_) => _rest(),
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: (details) {
          final box = context.findRenderObject() as RenderBox?;
          if (box == null) {
            return;
          }
          _track(details.localPosition, box.size);
        },
        onPanEnd: (_) => _rest(),
        onPanCancel: _rest,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(_rx.value)
            ..rotateY(_ry.value),
          child: Stack(
            children: [
              GySquircleContainer(
                width: widget.width,
                height: widget.height,
                radius: radius,
                padding: widget.padding ?? const EdgeInsets.all(22),
                color: colors.surface,
                border: BorderSide(
                  color: _active ? colors.accentBorder : colors.hairline,
                ),
                shadows: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.55),
                    offset: Offset(_ry.value * 18, 16 - _rx.value * 18),
                    blurRadius: 32,
                    spreadRadius: -12,
                  ),
                ],
                child: widget.child,
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: gyClipForSpotlight(
                    radius: radius,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(
                            _spotlight.dx * 2 - 1,
                            _spotlight.dy * 2 - 1,
                          ),
                          radius: 0.95,
                          colors: [
                            colors.accentLight.withValues(
                              alpha: _active ? 0.22 : 0.0,
                            ),
                            colors.accentLight.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget gyClipForSpotlight({required double radius, required Widget child}) {
  return ClipRSuperellipse(
    borderRadius: BorderRadius.circular(radius),
    child: child,
  );
}
