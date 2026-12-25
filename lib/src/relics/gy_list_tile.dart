import 'package:material_ui/material_ui.dart';

import '../foundation/gy_radii.dart';
import '../foundation/gy_theme.dart';
import 'gy_divider.dart';
import 'gy_squircle_container.dart';

/// Density for [GyListTile]. Standard rows are 66px; compact rows are 48px.
enum GyListTileDensity { standard, compact }

/// Row with leading, title, subtitle, and trailing slots.
class GyListTile extends StatelessWidget {
  const GyListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.destructive = false,
    this.dense = false,
    this.density,
    this.onTap,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool selected;
  final bool destructive;
  final bool dense;
  final GyListTileDensity? density;
  final VoidCallback? onTap;
  final bool enabled;

  bool get _compact =>
      density == GyListTileDensity.compact || dense;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final compact = _compact;
    final height = compact ? 48.0 : 66.0;
    final gap = compact ? 12.0 : 14.0;

    final titleColor = destructive
        ? colors.error
        : selected
            ? colors.accentLight
            : colors.text;

    Widget tile = Container(
      height: height,
      color: selected ? colors.accentTint : null,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: gap),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.titleSmall.copyWith(
                    fontSize: compact ? 14 : 15,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null && !compact) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.helper.copyWith(
                      fontSize: 13,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            DefaultTextStyle(
              style: theme.typography.helper.copyWith(
                fontSize: 12.5,
                color: selected ? colors.accentLight : colors.textSecondary,
              ),
              child: IconTheme(
                data: IconThemeData(
                  size: 17,
                  color: selected ? colors.accentLight : colors.textFaint,
                ),
                child: trailing!,
              ),
            ),
          ],
        ],
      ),
    );

    if (selected) {
      tile = Stack(
        children: [
          tile,
          Positioned(
            left: 0,
            top: compact ? 10 : 14,
            bottom: compact ? 10 : 14,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(3),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: tile,
      ),
    );
  }
}

/// Squircle surface that groups [GyListTile]s with hairline separators.
class GyListGroup extends StatelessWidget {
  const GyListGroup({
    super.key,
    required this.children,
    this.width,
  });

  final List<Widget> children;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(GyDivider(color: colors.hairline, thickness: 1));
      }
      items.add(children[i]);
    }

    return GySquircleContainer(
      width: width,
      radius: GyRadii.listGroup,
      color: colors.surface,
      border: BorderSide(color: colors.hairline),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }
}

/// 36px squircle icon well used as a compact list-tile leading slot.
class GyListIcon extends StatelessWidget {
  const GyListIcon({
    super.key,
    required this.icon,
    this.color,
    this.background,
    this.selected = false,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    return GySquircleContainer(
      width: 36,
      height: 36,
      radius: GyRadii.iconBox,
      color: background ?? (selected ? colors.accentTint : colors.raised),
      border: BorderSide(
        color: selected ? colors.accentBorder : colors.hairline,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 18,
        color: color ?? (selected ? colors.accentLight : colors.textSecondary),
      ),
    );
  }
}
