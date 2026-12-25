import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Visual recipes for [GySquircleContainer].
enum GySquircleVariant { solid, gradient, bordered, elevated }

/// Parent container with continuous iPhone-style corners.
///
/// Any child can live inside a [GySquircleContainer]. Use [variant] for the
/// Relics recipes, or override [color], [gradient], [border], [shadows],
/// [radius], [padding], [alignment], and size directly.
class GySquircleContainer extends StatelessWidget {
  const GySquircleContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.margin,
    this.color,
    this.gradient,
    this.border,
    this.shadows,
    this.radius,
    this.clipBehavior = Clip.antiAlias,
    this.variant = GySquircleVariant.solid,
    this.onTap,
  });

  /// Solid surface fill.
  const GySquircleContainer.solid({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.margin,
    this.color,
    this.radius,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
  })  : variant = GySquircleVariant.solid,
        gradient = null,
        border = null,
        shadows = null;

  /// Subtle top-lit gradient for depth.
  const GySquircleContainer.gradient({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.margin,
    this.gradient,
    this.radius,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
  })  : variant = GySquircleVariant.gradient,
        color = null,
        border = null,
        shadows = null;

  /// Transparent fill with a stronger hairline.
  const GySquircleContainer.bordered({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.margin,
    this.border,
    this.radius,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
  })  : variant = GySquircleVariant.bordered,
        color = null,
        gradient = null,
        shadows = null;

  /// Raised surface with a soft drop shadow.
  const GySquircleContainer.elevated({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.margin,
    this.color,
    this.shadows,
    this.radius,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
  })  : variant = GySquircleVariant.elevated,
        gradient = null,
        border = null;

  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Gradient? gradient;
  final BorderSide? border;
  final List<BoxShadow>? shadows;
  final double? radius;
  final Clip clipBehavior;
  final GySquircleVariant variant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final resolvedRadius = radius ?? GyRadii.container;

    final Color? fill;
    final Gradient? fillGradient;
    final BorderSide resolvedBorder;
    final List<BoxShadow>? resolvedShadows;

    switch (variant) {
      case GySquircleVariant.solid:
        fill = color ?? colors.surface;
        fillGradient = gradient;
        resolvedBorder = border ?? BorderSide(color: colors.hairline);
        resolvedShadows = shadows;
      case GySquircleVariant.gradient:
        fill = color;
        fillGradient = gradient ??
            const LinearGradient(
              begin: Alignment(-0.6, -1),
              end: Alignment(0.8, 1),
              colors: [Color(0xFF262A33), Color(0xFF14161B)],
              stops: [0, 0.7],
            );
        resolvedBorder = border ?? BorderSide(color: colors.hairline);
        resolvedShadows = shadows;
      case GySquircleVariant.bordered:
        fill = color ?? const Color(0x00000000);
        fillGradient = gradient;
        resolvedBorder = border ??
            const BorderSide(
              color: Color.fromRGBO(255, 255, 255, 0.18),
              width: 1.5,
            );
        resolvedShadows = shadows;
      case GySquircleVariant.elevated:
        fill = color ?? colors.raised;
        fillGradient = gradient;
        resolvedBorder = border ??
            const BorderSide(color: Color.fromRGBO(255, 255, 255, 0.04));
        resolvedShadows = shadows ??
            const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.95),
                offset: Offset(0, 26),
                blurRadius: 50,
                spreadRadius: -18,
              ),
            ];
    }

    final BorderSide paintBorder = resolvedBorder;

    final shape = gySquircleBorder(radius: resolvedRadius, side: paintBorder);

    Widget content = child ?? const SizedBox.shrink();
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (alignment != null) {
      content = Align(alignment: alignment!, child: content);
    }

    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: width,
      height: height,
      decoration: ShapeDecoration(
        color: fillGradient == null ? fill : null,
        gradient: fillGradient,
        shape: shape,
        shadows: resolvedShadows,
      ),
      child: clipBehavior == Clip.none
          ? content
          : gyClipSquircle(
              radius: resolvedRadius,
              clipBehavior: clipBehavior,
              child: content,
            ),
    );

    if (onTap != null) {
      box = Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: box,
        ),
      );
    }

    if (margin != null) {
      box = Padding(padding: margin!, child: box);
    }

    return box;
  }
}
