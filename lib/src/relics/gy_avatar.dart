import 'package:material_ui/material_ui.dart';

import '../foundation/gy_colors.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Circle or squircle silhouette for [GyAvatar].
enum GyAvatarShape { circle, squircle }

/// Size tokens for [GyAvatar]. Pixel sizes are 24 / 32 / 44 / 60 / 84.
enum GyAvatarSize { xs, sm, md, lg, xl }

/// Presence pip drawn on the corner of an avatar.
enum GyAvatarStatus { online, away, offline }

/// Portrait, initials, or icon fallback in five sizes.
class GyAvatar extends StatelessWidget {
  const GyAvatar({
    super.key,
    this.image,
    this.child,
    this.initials,
    this.fallbackIcon = Icons.person_outline,
    this.size = GyAvatarSize.md,
    this.extent,
    this.shape = GyAvatarShape.circle,
    this.status,
    this.statusColor,
    this.backgroundColor,
  });

  final ImageProvider? image;
  final Widget? child;
  final String? initials;
  final IconData fallbackIcon;
  final GyAvatarSize size;
  final double? extent;
  final GyAvatarShape shape;
  final GyAvatarStatus? status;
  final Color? statusColor;
  final Color? backgroundColor;

  double get _size {
    if (extent != null) return extent!;
    switch (size) {
      case GyAvatarSize.xs:
        return 24;
      case GyAvatarSize.sm:
        return 32;
      case GyAvatarSize.md:
        return 44;
      case GyAvatarSize.lg:
        return 60;
      case GyAvatarSize.xl:
        return 84;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final dim = _size;
    final circular = shape == GyAvatarShape.circle;
    final radius = circular ? dim / 2 : GyRadii.avatarSquircle(dim);
    final statusDim = dim * 0.27 < 10 ? 10.0 : dim * 0.27;

    Widget inner;
    if (child != null) {
      inner = child!;
    } else if (image != null) {
      inner = Image(
        image: image!,
        fit: BoxFit.cover,
        width: dim,
        height: dim,
        errorBuilder: (_, __, ___) => _fallback(colors, dim),
      );
    } else {
      inner = _fallback(colors, dim);
    }

    Widget clipped;
    if (circular) {
      clipped = ClipOval(child: inner);
    } else {
      clipped = gyClipSquircle(radius: radius, child: inner);
    }

    Color? pip = statusColor;
    if (pip == null && status != null) {
      switch (status!) {
        case GyAvatarStatus.online:
          pip = colors.success;
        case GyAvatarStatus.away:
          pip = colors.warning;
        case GyAvatarStatus.offline:
          pip = colors.textFaint;
      }
    }

    return SizedBox(
      width: dim,
      height: dim,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: image == null && child == null && initials != null
                    ? null
                    : (backgroundColor ?? colors.neutral),
                gradient: image == null && child == null && initials != null
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [colors.initialsStart, colors.initialsEnd],
                      )
                    : null,
                shape: gyShapeBorder(radius: radius, circular: circular),
              ),
              child: clipped,
            ),
          ),
          if (pip != null)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: statusDim,
                height: statusDim,
                decoration: BoxDecoration(
                  color: pip,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.canvas, width: 2.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallback(GyColors colors, double dim) {
    if (initials != null && initials!.isNotEmpty) {
      return Center(
        child: Text(
          initials!,
          style: TextStyle(
            color: colors.initialsText,
            fontWeight: FontWeight.w600,
            fontSize: dim * 0.34,
            height: 1,
          ),
        ),
      );
    }
    return Center(
      child: Icon(
        fallbackIcon,
        size: dim * 0.5,
        color: colors.textSecondary,
      ),
    );
  }
}

/// Overlapping row of avatars with an optional overflow count.
class GyAvatarGroup extends StatelessWidget {
  const GyAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 3,
    this.size = GyAvatarSize.md,
    this.overlap = 14,
    this.shape = GyAvatarShape.circle,
  });

  final List<GyAvatar> avatars;
  final int max;
  final GyAvatarSize size;
  final double overlap;
  final GyAvatarShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = GyTheme.of(context).colors;
    final visible = avatars.take(max).toList();
    final overflow = avatars.length - visible.length;
    final dim = visible.isEmpty
        ? _sizePixels(size)
        : (visible.first.extent ?? _sizePixels(visible.first.size));

    final items = <GyAvatar>[
      ...visible,
      if (overflow > 0)
        GyAvatar(
          initials: '+$overflow',
          size: size,
          extent: dim,
          shape: shape,
        ),
    ];

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final width = dim + (items.length - 1) * (dim - overlap);

    return SizedBox(
      height: dim,
      width: width,
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++)
            Positioned(
              left: i * (dim - overlap),
              child: _ring(colors, items[i], dim),
            ),
        ],
      ),
    );
  }

  Widget _ring(GyColors colors, GyAvatar avatar, double dim) {
    return Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        shape: avatar.shape == GyAvatarShape.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: avatar.shape == GyAvatarShape.squircle
            ? BorderRadius.circular(GyRadii.avatarSquircle(dim))
            : null,
        boxShadow: [
          BoxShadow(color: colors.avatarRing, spreadRadius: 3),
        ],
      ),
      child: GyAvatar(
        image: avatar.image,
        initials: avatar.initials,
        fallbackIcon: avatar.fallbackIcon,
        size: avatar.size,
        extent: dim,
        shape: shape,
        status: avatar.status,
        statusColor: avatar.statusColor,
        backgroundColor: avatar.backgroundColor,
        child: avatar.child,
      ),
    );
  }

  double _sizePixels(GyAvatarSize size) {
    switch (size) {
      case GyAvatarSize.xs:
        return 24;
      case GyAvatarSize.sm:
        return 32;
      case GyAvatarSize.md:
        return 44;
      case GyAvatarSize.lg:
        return 60;
      case GyAvatarSize.xl:
        return 84;
    }
  }
}
