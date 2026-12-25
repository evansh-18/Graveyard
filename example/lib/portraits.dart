import 'package:material_ui/material_ui.dart';

/// Illustrated portrait used by the Relics gallery, matching the spec art.
class GyPortrait extends StatelessWidget {
  const GyPortrait({
    super.key,
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.skin,
    required this.hair,
    required this.shirt,
  });

  const GyPortrait.violet({super.key})
      : backgroundStart = const Color(0xFF3A3470),
        backgroundEnd = const Color(0xFF1B1A33),
        skin = const Color(0xFFE8C4A8),
        hair = const Color(0xFF2A2233),
        shirt = const Color(0xFF8B7CFF);

  const GyPortrait.green({super.key})
      : backgroundStart = const Color(0xFF1F4A44),
        backgroundEnd = const Color(0xFF101F22),
        skin = const Color(0xFFC68E6A),
        hair = const Color(0xFF15171A),
        shirt = const Color(0xFF4ADE80);

  const GyPortrait.amber({super.key})
      : backgroundStart = const Color(0xFF5A3A3A),
        backgroundEnd = const Color(0xFF241A22),
        skin = const Color(0xFFF0D2B8),
        hair = const Color(0xFF6B3E2E),
        shirt = const Color(0xFFF5B942);

  final Color backgroundStart;
  final Color backgroundEnd;
  final Color skin;
  final Color hair;
  final Color shirt;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PortraitPainter(
        backgroundStart: backgroundStart,
        backgroundEnd: backgroundEnd,
        skin: skin,
        hair: hair,
        shirt: shirt,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter({
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.skin,
    required this.hair,
    required this.shirt,
  });

  final Color backgroundStart;
  final Color backgroundEnd;
  final Color skin;
  final Color hair;
  final Color shirt;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [backgroundStart, backgroundEnd],
        ).createShader(rect),
    );

    final sx = size.width / 100;
    final sy = size.height / 100;
    canvas.save();
    canvas.scale(sx, sy);

    final shirtPath = Path()
      ..moveTo(14, 100)
      ..cubicTo(16, 80, 30, 71, 50, 71)
      ..cubicTo(70, 71, 84, 80, 86, 100)
      ..close();
    canvas.drawPath(shirtPath, Paint()..color = shirt);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43, 58, 14, 16),
        const Radius.circular(5),
      ),
      Paint()..color = skin,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 45), width: 36, height: 42),
      Paint()..color = skin,
    );

    final hairPath = Path()
      ..moveTo(31, 44)
      ..cubicTo(30, 27, 40, 19, 50, 19)
      ..cubicTo(60, 19, 70, 27, 69, 44)
      ..cubicTo(67, 36, 63, 32, 58, 31)
      ..cubicTo(52, 35, 43, 36, 36, 34)
      ..cubicTo(33, 36, 32, 40, 31, 44)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = hair);

    final eye = Paint()..color = const Color(0xFF1A1B20);
    canvas.drawCircle(const Offset(43.5, 46), 1.7, eye);
    canvas.drawCircle(const Offset(56.5, 46), 1.7, eye);
    canvas.drawPath(
      Path()
        ..moveTo(45.5, 54.5)
        ..quadraticBezierTo(50, 56.5, 54.5, 54.5),
      Paint()
        ..color = const Color(0xB31A1B20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter oldDelegate) {
    return oldDelegate.backgroundStart != backgroundStart ||
        oldDelegate.shirt != shirt;
  }
}

/// Night landscape used as a clipped squircle child.
class GyNightScene extends StatelessWidget {
  const GyNightScene({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _NightPainter(),
      child: SizedBox.expand(),
    );
  }
}

class _NightPainter extends CustomPainter {
  const _NightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2B2750), Color(0xFF0F1016)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(size.width * 0.70, size.height * 0.28),
      size.width * 0.11,
      Paint()..color = const Color(0xE6C9C2FF),
    );
    final ridge = Path()
      ..moveTo(0, size.height * 0.74)
      ..lineTo(size.width * 0.26, size.height * 0.48)
      ..lineTo(size.width * 0.45, size.height * 0.66)
      ..lineTo(size.width * 0.64, size.height * 0.44)
      ..lineTo(size.width, size.height * 0.76)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF1C1F26));
    final front = Path()
      ..moveTo(0, size.height * 0.85)
      ..lineTo(size.width * 0.34, size.height * 0.64)
      ..lineTo(size.width * 0.59, size.height * 0.83)
      ..lineTo(size.width * 0.80, size.height * 0.67)
      ..lineTo(size.width, size.height * 0.85)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF14161B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
