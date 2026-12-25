import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../foundation/gy_springs.dart';

/// Cascades children into view with a spring slide and fade.
class GyStaggeredList extends StatefulWidget {
  const GyStaggeredList({
    super.key,
    required this.children,
    this.staggerDelay = const Duration(milliseconds: 70),
    this.slideOffset = 18,
    this.spring = GySprings.snappy,
    this.replayKey,
    this.axis = Axis.vertical,
    this.spacing = 10,
    this.crossAxisCount,
  });

  /// Items to cascade in.
  final List<Widget> children;

  /// Delay between each child's entrance.
  final Duration staggerDelay;

  /// Initial slide distance in logical pixels.
  final double slideOffset;

  /// Spring used for each child's entrance.
  final SpringDescription spring;

  /// Changing this value replays the cascade.
  final Object? replayKey;

  /// Layout axis for a list. Ignored when [crossAxisCount] is set.
  final Axis axis;

  /// Gap between children.
  final double spacing;

  /// When set, children are laid out as a grid with this column count.
  final int? crossAxisCount;

  @override
  State<GyStaggeredList> createState() => _GyStaggeredListState();
}

class _GyStaggeredListState extends State<GyStaggeredList>
    with TickerProviderStateMixin {
  final List<GySpringDriver> _drivers = <GySpringDriver>[];
  final List<Timer> _timers = <Timer>[];
  int _generation = 0;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _rebuildDrivers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_played) {
      _played = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(GyStaggeredList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _disposeDrivers();
      _rebuildDrivers();
    }
    if (oldWidget.replayKey != widget.replayKey ||
        oldWidget.children.length != widget.children.length) {
      _play();
    }
  }

  void _rebuildDrivers() {
    for (var i = 0; i < widget.children.length; i++) {
      _drivers.add(
        GySpringDriver(
          vsync: this,
          spring: widget.spring,
          initialValue: 0,
        )..controller.addListener(_tick),
      );
    }
  }

  void _disposeDrivers() {
    for (final driver in _drivers) {
      driver.controller.removeListener(_tick);
      driver.dispose();
    }
    _drivers.clear();
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  void _play() {
    final generation = ++_generation;
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    final reduce = gyReduceMotionOf(context);
    for (final driver in _drivers) {
      driver.spring = widget.spring;
      driver.jumpTo(reduce ? 1 : 0);
    }
    if (reduce) {
      return;
    }
    for (var i = 0; i < _drivers.length; i++) {
      final index = i;
      _timers.add(
        Timer(widget.staggerDelay * index, () {
          if (!mounted || generation != _generation) {
            return;
          }
          _drivers[index].animateTo(1, reduceMotion: false);
        }),
      );
    }
  }

  @override
  void dispose() {
    _generation++;
    for (final timer in _timers) {
      timer.cancel();
    }
    _disposeDrivers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      for (var i = 0; i < widget.children.length; i++)
        _StaggeredChild(
          progress: i < _drivers.length ? _drivers[i].value.clamp(0.0, 1.0) : 1,
          slideOffset: widget.slideOffset,
          axis: widget.axis,
          child: widget.children[i],
        ),
    ];

    if (widget.crossAxisCount != null) {
      return GridView.count(
        crossAxisCount: widget.crossAxisCount!,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: widget.spacing,
        crossAxisSpacing: widget.spacing,
        children: items,
      );
    }

    if (widget.axis == Axis.horizontal) {
      return Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: widget.spacing),
            items[i],
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: widget.spacing),
          items[i],
        ],
      ],
    );
  }
}

class _StaggeredChild extends StatelessWidget {
  const _StaggeredChild({
    required this.progress,
    required this.slideOffset,
    required this.axis,
    required this.child,
  });

  final double progress;
  final double slideOffset;
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final remaining = 1 - progress;
    final offset = axis == Axis.vertical
        ? Offset(0, remaining * slideOffset)
        : Offset(remaining * slideOffset, 0);
    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: offset,
        child: child,
      ),
    );
  }
}
