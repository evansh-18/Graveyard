import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_theme.dart';
import 'gy_squircle_container.dart';

/// Content surface built on [GySquircleContainer].
///
/// Provide [header], [child], and [footer] slots. Set [elevated] and
/// [selected] for the interactive Relics treatment, and [onTap] to make the
/// card tappable.
class GyCard extends StatelessWidget {
  const GyCard({
    super.key,
    this.header,
    this.child,
    this.footer,
    this.elevated = false,
    this.selected = false,
    this.onTap,
    this.padding,
    this.width,
    this.height,
    this.radius,
  });

  final Widget? header;
  final Widget? child;
  final Widget? footer;
  final bool elevated;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final double? radius;

  bool get _structured => header != null || footer != null;

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final resolvedRadius = radius ?? GyRadii.card;
    final raised = elevated || selected;

    final border = selected
        ? BorderSide(color: colors.accent.withValues(alpha: 0.35))
        : BorderSide(color: colors.hairline);

    final shadows = raised
        ? [
            const BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.9),
              offset: Offset(0, 24),
              blurRadius: 50,
              spreadRadius: -20,
            ),
            if (selected)
              BoxShadow(
                color: colors.accent.withValues(alpha: 0.25),
                spreadRadius: 1,
              ),
          ]
        : null;

    Widget? body = child;
    if (!_structured) {
      body = Padding(
        padding: padding ?? const EdgeInsets.all(22),
        child: child ?? const SizedBox.shrink(),
      );
    } else if (padding != null && child != null) {
      body = Padding(padding: padding!, child: child);
    } else if (child != null) {
      body = Padding(padding: const EdgeInsets.all(18), child: child);
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (header != null)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.hairline)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: header,
            ),
          ),
        if (body != null)
          height == null ? body : Expanded(child: body),
        if (footer != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.015),
              border: Border(top: BorderSide(color: colors.hairline)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: footer,
            ),
          ),
      ],
    );

    return GySquircleContainer(
      width: width,
      height: height,
      radius: resolvedRadius,
      color: raised ? colors.raised : colors.surface,
      border: border,
      shadows: shadows,
      onTap: onTap,
      child: column,
    );
  }
}
