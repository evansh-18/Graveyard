import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Named spring presets used by Wraiths.
enum GySpringPreset { snappy, bouncy, gentle, stiff }

/// Spring physics presets for Graveyard motion.
///
/// Every Wraith defaults to one of these [SpringDescription]s and accepts a
/// custom spring from callers.
class GySprings {
  const GySprings._();

  /// Quick, slightly damped response for taps and indicators.
  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 28,
  );

  /// Underdamped spring with a visible overshoot.
  static const SpringDescription bouncy = SpringDescription(
    mass: 1,
    stiffness: 280,
    damping: 14,
  );

  /// Soft settle for counters, expanders, and fades.
  static const SpringDescription gentle = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 22,
  );

  /// High-stiffness spring that arrives with almost no bounce.
  static const SpringDescription stiff = SpringDescription(
    mass: 1,
    stiffness: 620,
    damping: 42,
  );

  /// Resolves a [GySpringPreset] to its [SpringDescription].
  static SpringDescription of(GySpringPreset preset) {
    switch (preset) {
      case GySpringPreset.snappy:
        return snappy;
      case GySpringPreset.bouncy:
        return bouncy;
      case GySpringPreset.gentle:
        return gentle;
      case GySpringPreset.stiff:
        return stiff;
    }
  }

  /// Builds a [SpringSimulation] from [start] to [end].
  static SpringSimulation simulation({
    required SpringDescription spring,
    required double start,
    required double end,
    double velocity = 0,
  }) {
    return SpringSimulation(spring, start, end, velocity);
  }
}

/// Maps a unit interval onto a spring simulation from 0 to 1.
///
/// Use this when an [AnimationController] is driven by a duration rather than
/// [AnimationController.animateWith]. Interactive Wraiths prefer genuine
/// [SpringSimulation]s; this curve is the duration-based counterpart.
class GySpringCurve extends Curve {
  /// Creates a curve that follows [spring] across [duration].
  GySpringCurve({
    this.spring = GySprings.snappy,
    this.duration = const Duration(milliseconds: 640),
  }) : _simulation = SpringSimulation(spring, 0, 1, 0);

  /// Spring used to sample the curve.
  final SpringDescription spring;

  /// Time window mapped onto `t` in `[0, 1]`.
  final Duration duration;

  final SpringSimulation _simulation;

  @override
  double transformInternal(double t) {
    if (t <= 0) {
      return 0;
    }
    if (t >= 1) {
      return 1;
    }
    final seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
    return _simulation.x(t * seconds);
  }
}

/// Whether the host asked for reduced motion.
bool gyReduceMotionOf(BuildContext context) {
  return MediaQuery.disableAnimationsOf(context);
}

/// Drives an [AnimationController] with [SpringSimulation]s.
///
/// When [animateTo] is called with reduced motion, the controller jumps to the
/// target and does not start a ticker.
class GySpringDriver {
  /// Creates a driver. Unbounded controllers are the default so springs can
  /// overshoot.
  GySpringDriver({
    required TickerProvider vsync,
    this.spring = GySprings.snappy,
    double initialValue = 0,
    bool unbounded = true,
  }) : controller = unbounded
            ? AnimationController.unbounded(vsync: vsync, value: initialValue)
            : AnimationController(vsync: vsync, value: initialValue);

  /// Underlying controller. Listen to this from widgets.
  final AnimationController controller;

  /// Default spring used by [animateTo].
  SpringDescription spring;

  /// Current animated value.
  double get value => controller.value;

  /// Animates toward [target] with spring physics, or jumps when
  /// [reduceMotion] is true.
  TickerFuture animateTo(
    double target, {
    required bool reduceMotion,
    double? velocity,
    SpringDescription? spring,
  }) {
    if (reduceMotion) {
      controller.value = target;
      return TickerFuture.complete();
    }
    return controller.animateWith(
      GySprings.simulation(
        spring: spring ?? this.spring,
        start: controller.value,
        end: target,
        velocity: velocity ?? controller.velocity,
      ),
    );
  }

  /// Jumps to [target] without animating.
  void jumpTo(double target) {
    controller.value = target;
  }

  /// Releases the controller.
  void dispose() {
    controller.dispose();
  }
}
