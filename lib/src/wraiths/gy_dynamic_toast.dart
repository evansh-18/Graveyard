import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../foundation/gy_colors.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Handle returned by [GyDynamicToast.show] and [GyToastOverlay.show].
class GyToastHandle {
  GyToastHandle._(this._dismiss);

  final VoidCallback _dismiss;
  bool _closed = false;

  /// Dismisses the toast if it is still visible.
  void dismiss() {
    if (_closed) {
      return;
    }
    _closed = true;
    _dismiss();
  }
}

/// Imperative overlay helper for [GyDynamicToast].
class GyToastOverlay {
  const GyToastOverlay._();

  static final List<GyToastHandle> _open = <GyToastHandle>[];

  /// Springs a toast into the nearest [Overlay].
  static GyToastHandle show(
    BuildContext context, {
    required String title,
    String? subtitle,
    GyTone tone = GyTone.accent,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
    SpringDescription spring = GySprings.bouncy,
    Alignment alignment = Alignment.topCenter,
  }) {
    return GyDynamicToast.show(
      context,
      title: title,
      subtitle: subtitle,
      tone: tone,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      spring: spring,
      alignment: alignment,
    );
  }

  /// Dismisses every toast opened through this helper.
  static void dismissAll() {
    for (final handle in List<GyToastHandle>.of(_open)) {
      handle.dismiss();
    }
    _open.clear();
  }

  static void _track(GyToastHandle handle) {
    _open.add(handle);
  }

  static void _untrack(GyToastHandle handle) {
    _open.remove(handle);
  }
}

/// Floating status pill that springs open from a compact icon into a banner.
class GyDynamicToast extends StatefulWidget {
  const GyDynamicToast({
    super.key,
    required this.title,
    this.subtitle,
    this.tone = GyTone.accent,
    this.actionLabel,
    this.onAction,
    this.expanded = true,
    this.spring = GySprings.bouncy,
    this.icon,
  });

  /// Primary message.
  final String title;

  /// Optional supporting line.
  final String? subtitle;

  /// Semantic tone.
  final GyTone tone;

  /// Optional action button label.
  final String? actionLabel;

  /// Called when the action button is pressed.
  final VoidCallback? onAction;

  /// When true, the banner is open. When false, only the compact icon shows.
  final bool expanded;

  /// Spring used to open and close the pill.
  final SpringDescription spring;

  /// Optional leading icon. Defaults to a tone-specific glyph.
  final IconData? icon;

  /// Springs a toast into the nearest overlay and auto-dismisses it.
  static GyToastHandle show(
    BuildContext context, {
    required String title,
    String? subtitle,
    GyTone tone = GyTone.accent,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
    SpringDescription spring = GySprings.bouncy,
    Alignment alignment = Alignment.topCenter,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry entry;
    var expanded = false;

    void close() {
      if (entry.mounted) {
        entry.remove();
      }
    }

    late final GyToastHandle handle;
    handle = GyToastHandle._(() {
      GyToastOverlay._untrack(handle);
      close();
    });

    entry = OverlayEntry(
      builder: (context) {
        return _ToastHost(
          alignment: alignment,
          duration: duration,
          onReady: () {
            expanded = true;
          },
          onExpired: handle.dismiss,
          builder: (context, open) {
            return GyDynamicToast(
              title: title,
              subtitle: subtitle,
              tone: tone,
              actionLabel: actionLabel,
              onAction: () {
                onAction?.call();
                handle.dismiss();
              },
              expanded: open || expanded,
              spring: spring,
            );
          },
        );
      },
    );

    overlay.insert(entry);
    GyToastOverlay._track(handle);
    return handle;
  }

  @override
  State<GyDynamicToast> createState() => _GyDynamicToastState();
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.alignment,
    required this.duration,
    required this.builder,
    required this.onReady,
    required this.onExpired,
  });

  final Alignment alignment;
  final Duration duration;
  final Widget Function(BuildContext context, bool open) builder;
  final VoidCallback onReady;
  final VoidCallback onExpired;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> {
  bool _open = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() => _open = true);
      widget.onReady();
      _timer = Timer(widget.duration, widget.onExpired);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: widget.alignment,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: widget.builder(context, _open),
        ),
      ),
    );
  }
}

class _GyDynamicToastState extends State<GyDynamicToast>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;

  @override
  void initState() {
    super.initState();
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: widget.expanded ? 1 : 0,
    )..controller.addListener(_tick);
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.expanded && _driver.value == 0) {
      _driver.animateTo(1, reduceMotion: gyReduceMotionOf(context));
    }
  }

  @override
  void didUpdateWidget(GyDynamicToast oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driver.spring = widget.spring;
    if (oldWidget.expanded != widget.expanded) {
      _driver.animateTo(
        widget.expanded ? 1 : 0,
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

  IconData get _icon {
    if (widget.icon != null) {
      return widget.icon!;
    }
    switch (widget.tone) {
      case GyTone.success:
        return Icons.check_circle_outline;
      case GyTone.warning:
        return Icons.warning_amber_rounded;
      case GyTone.error:
        return Icons.error_outline;
      case GyTone.accent:
      case GyTone.neutral:
        return Icons.auto_awesome;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final t = _driver.value.clamp(0.0, 1.15);
    final tone = widget.tone;
    final fill = Color.alphaBlend(colors.toneFill(tone), colors.raised);
    final border = colors.toneBorder(tone);
    final foreground = colors.toneForeground(tone);

    return UnconstrainedBox(
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 44,
            maxWidth: 420 * t.clamp(0.2, 1.0) + 44 * (1 - t.clamp(0.0, 1.0)),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: gySquircleBorder(
                radius: GyRadii.xl,
                side: BorderSide(color: border),
              ),
              shadows: [
                BoxShadow(
                  color: colors
                      .tone(tone)
                      .withValues(alpha: 0.28 * t.clamp(0.0, 1.0)),
                  blurRadius: 24,
                  spreadRadius: -8,
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10 + 6 * t.clamp(0.0, 1.0),
                vertical: 10,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_icon, size: 18, color: foreground),
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: t.clamp(0.0, 1.0),
                      child: Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 260,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: theme.typography.titleSmall,
                                    ),
                                    if (widget.subtitle != null)
                                      Text(
                                        widget.subtitle!,
                                        style: theme.typography.helper,
                                      ),
                                  ],
                                ),
                              ),
                              if (widget.actionLabel != null) ...[
                                const SizedBox(width: 12),
                                GestureDetector(
                                  onTap: widget.onAction,
                                  child: Text(
                                    widget.actionLabel!,
                                    style: theme.typography
                                        .button(13)
                                        .copyWith(color: foreground),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
