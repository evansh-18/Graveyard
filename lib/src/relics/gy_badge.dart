import 'package:material_ui/material_ui.dart';

import '../foundation/gy_colors.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Kind of [GyBadge].
enum GyBadgeKind { count, dot, status }

/// Counts, dots, and semantic status labels. Pass [child] to anchor the badge
/// to an icon or avatar.
class GyBadge extends StatelessWidget {
  const GyBadge({
    super.key,
    this.count,
    this.max = 99,
    this.dot = false,
    this.label,
    this.tone = GyTone.accent,
    this.neutral = false,
    this.child,
    this.alignment = Alignment.topRight,
  });

  /// Count pill, e.g. `3`, `12`, `99+`.
  const GyBadge.count(
    this.count, {
    super.key,
    this.max = 99,
    this.neutral = false,
    this.child,
    this.alignment = Alignment.topRight,
  })  : dot = false,
        label = null,
        tone = GyTone.accent;

  /// Small status dot.
  const GyBadge.dot({
    super.key,
    this.tone = GyTone.accent,
    this.child,
    this.alignment = Alignment.topRight,
  })  : count = null,
        max = 99,
        dot = true,
        label = null,
        neutral = false;

  /// Semantic status label such as Active, Pending, Error, or Beta.
  const GyBadge.status(
    this.label, {
    super.key,
    this.tone = GyTone.success,
    this.child,
  })  : count = null,
        max = 99,
        dot = false,
        neutral = false,
        alignment = Alignment.topRight;

  /// Anchors [badge] to [child], typically an icon or avatar.
  factory GyBadge.wrap({
    required Widget child,
    Key? key,
    int? count,
    int max = 99,
    bool dot = false,
    GyTone tone = GyTone.accent,
    bool neutral = false,
  }) {
    return GyBadge(
      key: key,
      count: count,
      max: max,
      dot: dot,
      tone: tone,
      neutral: neutral,
      child: child,
    );
  }

  final int? count;
  final int max;
  final bool dot;
  final String? label;
  final GyTone tone;
  final bool neutral;
  final Widget? child;
  final Alignment alignment;

  GyBadgeKind get kind {
    if (dot) return GyBadgeKind.dot;
    if (label != null) return GyBadgeKind.status;
    return GyBadgeKind.count;
  }

  @override
  Widget build(BuildContext context) {
    final badge = _GyBadgeMark(
      count: count,
      max: max,
      dot: dot,
      label: label,
      tone: tone,
      neutral: neutral,
    );

    if (child == null) return badge;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        Positioned(
          top: dot ? -2 : -6,
          right: dot ? -2 : -8,
          child: badge,
        ),
      ],
    );
  }
}

class _GyBadgeMark extends StatelessWidget {
  const _GyBadgeMark({
    required this.count,
    required this.max,
    required this.dot,
    required this.label,
    required this.tone,
    required this.neutral,
  });

  final int? count;
  final int max;
  final bool dot;
  final String? label;
  final GyTone tone;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;

    if (dot) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: colors.tone(tone),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: colors.canvas, spreadRadius: 2.5),
          ],
        ),
      );
    }

    if (label != null) {
      final fg = colors.toneForeground(tone);
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: ShapeDecoration(
          color: colors.toneFill(tone),
          shape: gySquircleBorder(
            radius: GyRadii.tag,
            side: BorderSide(color: colors.toneBorder(tone)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.tone(tone),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label!,
              style: theme.typography.caption.copyWith(
                color: fg,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final value = count ?? 0;
    final text = value > max ? '$max+' : '$value';
    final bg = neutral ? colors.neutral : colors.accent;
    final fg = neutral ? colors.text : colors.onAccent;

    return Container(
      height: 22,
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
        border: neutral ? Border.all(color: colors.hairlineStrong) : null,
        boxShadow: [
          BoxShadow(color: colors.canvas, spreadRadius: 2.5),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: theme.typography.caption.copyWith(color: fg, fontSize: 12),
      ),
    );
  }
}
