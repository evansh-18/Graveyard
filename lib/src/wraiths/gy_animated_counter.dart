import 'package:material_ui/material_ui.dart';

import '../foundation/gy_springs.dart';
import '../foundation/gy_theme.dart';

/// Dashboard-style counter that rolls digits with spring physics.
///
/// On first mount the value animates from [from] (default `0`). Later [value]
/// changes roll smoothly to the new number. Digits use tabular figures so the
/// layout stays stable while rolling.
class GyAnimatedCounter extends StatefulWidget {
  const GyAnimatedCounter({
    super.key,
    required this.value,
    this.from = 0,
    this.prefix,
    this.suffix,
    this.fractionDigits = 0,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.style,
    this.spring = GySprings.gentle,
    this.animateOnMount = true,
  });

  /// Target numeric value.
  final num value;

  /// Starting value used on first mount when [animateOnMount] is true.
  final num from;

  /// Optional text placed before the number.
  final String? prefix;

  /// Optional text placed after the number.
  final String? suffix;

  /// Digits after the decimal separator.
  final int fractionDigits;

  /// Grouping separator for thousands. Pass an empty string to disable.
  final String thousandsSeparator;

  /// Decimal separator.
  final String decimalSeparator;

  /// Optional text style. Tabular figures are applied if missing.
  final TextStyle? style;

  /// Spring used for the numeric transition.
  final SpringDescription spring;

  /// When true, the first frame starts at [from] and springs to [value].
  final bool animateOnMount;

  @override
  State<GyAnimatedCounter> createState() => _GyAnimatedCounterState();
}

class _GyAnimatedCounterState extends State<GyAnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final GySpringDriver _driver;
  late double _from;
  late double _to;

  @override
  void initState() {
    super.initState();
    _from = widget.animateOnMount
        ? widget.from.toDouble()
        : widget.value.toDouble();
    _to = widget.value.toDouble();
    _driver = GySpringDriver(
      vsync: this,
      spring: widget.spring,
      initialValue: 0,
    )..controller.addListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_driver.value == 0 && _from != _to) {
      _driver.animateTo(1, reduceMotion: gyReduceMotionOf(context));
    } else if (_from == _to) {
      _driver.jumpTo(1);
    }
  }

  @override
  void didUpdateWidget(GyAnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driver.spring = widget.spring;
    if (oldWidget.value != widget.value) {
      _from = _current;
      _to = widget.value.toDouble();
      _driver.jumpTo(0);
      _driver.animateTo(1, reduceMotion: gyReduceMotionOf(context));
    }
  }

  void _tick() {
    if (mounted) {
      setState(() {});
    }
  }

  double get _current {
    final t = _driver.value.clamp(0.0, 1.2);
    return _from + (_to - _from) * t;
  }

  @override
  void dispose() {
    _driver.controller.removeListener(_tick);
    _driver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final base =
        widget.style ??
        theme.typography.display.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final style = base.fontFeatures == null
        ? base.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
        : base;

    final formatted = gyFormatCounter(
      widget.value,
      fractionDigits: widget.fractionDigits,
      thousandsSeparator: widget.thousandsSeparator,
      decimalSeparator: widget.decimalSeparator,
    );

    return Semantics(
      label: '${widget.prefix ?? ''}$formatted${widget.suffix ?? ''}',
      value: formatted,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.prefix != null) Text(widget.prefix!, style: style),
          _RollingNumber(
            from: gyFormatCounter(
              _from,
              fractionDigits: widget.fractionDigits,
              thousandsSeparator: widget.thousandsSeparator,
              decimalSeparator: widget.decimalSeparator,
            ),
            to: formatted,
            progress: _driver.controller.isAnimating
                ? _driver.value.clamp(0.0, 1.0)
                : 1,
            style: style,
          ),
          if (widget.suffix != null) Text(widget.suffix!, style: style),
        ],
      ),
    );
  }
}

/// Formats [value] with optional thousands separators and fraction digits.
String gyFormatCounter(
  num value, {
  int fractionDigits = 0,
  String thousandsSeparator = ',',
  String decimalSeparator = '.',
}) {
  final negative = value < 0;
  final abs = value.abs();
  final fixed = abs.toStringAsFixed(fractionDigits);
  final parts = fixed.split('.');
  final whole = parts[0];
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final remaining = whole.length - i;
    if (i > 0 && thousandsSeparator.isNotEmpty && remaining % 3 == 0) {
      grouped.write(thousandsSeparator);
    }
    grouped.write(whole[i]);
  }
  final fraction = fractionDigits > 0 ? '$decimalSeparator${parts[1]}' : '';
  return '${negative ? '-' : ''}$grouped$fraction';
}

class _RollingNumber extends StatelessWidget {
  const _RollingNumber({
    required this.from,
    required this.to,
    required this.progress,
    required this.style,
  });

  final String from;
  final String to;
  final double progress;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final settled = progress >= 1;
    final width = settled
        ? to.length
        : (from.length > to.length ? from.length : to.length);
    final start = settled ? to : from.padLeft(width);
    final end = settled ? to : to.padLeft(width);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < width; i++)
          if (_isDigit(end[i]) || _isDigit(start[i]))
            _DigitReel(
              reel: _reel(start[i], end[i], progress),
              width: painter.width,
              height: painter.height,
              style: style,
            )
          else if (end[i] != ' ')
            Text(end[i], style: style)
          else if (start[i] != ' ')
            Text(start[i], style: style),
      ],
    );
  }

  double _reel(String start, String end, double t) {
    final a = _isDigit(start) ? int.parse(start) : 0;
    final b = _isDigit(end) ? int.parse(end) : 0;
    return a + (b - a) * t;
  }

  bool _isDigit(String glyph) {
    if (glyph.isEmpty || glyph == ' ') {
      return false;
    }
    final code = glyph.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }
}

class _DigitReel extends StatelessWidget {
  const _DigitReel({
    required this.reel,
    required this.width,
    required this.height,
    required this.style,
  });

  final double reel;
  final double width;
  final double height;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final offset = -(reel % 10) * height;
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: height * 11,
          child: Transform.translate(
            offset: Offset(0, offset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i <= 10; i++)
                  SizedBox(
                    height: height,
                    child: Center(child: Text('${i % 10}', style: style)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
