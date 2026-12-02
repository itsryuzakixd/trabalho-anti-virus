import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Logo do app: escudo com lupa e check, desenhado em código (sem arquivo de imagem).
class AppLogo extends StatelessWidget {
  final double size;
  final bool glow;
  const AppLogo({super.key, this.size = 48, this.glow = false});

  @override
  Widget build(BuildContext context) {
    final painted = CustomPaint(size: Size.square(size), painter: const _LogoPainter());
    if (!glow) return SizedBox.square(dimension: size, child: painted);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.28),
            blurRadius: size * 0.6,
            spreadRadius: size * 0.05,
          ),
        ],
      ),
      child: painted,
    );
  }
}

class LogoWordmark extends StatelessWidget {
  final double fontSize;
  const LogoWordmark({super.key, this.fontSize = 18});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        const TextSpan(text: 'SCANNER', style: TextStyle(color: Colors.white)),
        TextSpan(text: ' VT', style: TextStyle(color: AppColors.cyan, shadows: [
          Shadow(color: AppColors.cyan.withValues(alpha: 0.6), blurRadius: 12),
        ])),
      ]),
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, letterSpacing: 2.5),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    const rect = Rect.fromLTWH(0, 0, 100, 100);

    final shield = Path()
      ..moveTo(50, 5)
      ..lineTo(89, 19)
      ..lineTo(89, 50)
      ..cubicTo(89, 75, 72, 90, 50, 96)
      ..cubicTo(28, 90, 11, 75, 11, 50)
      ..lineTo(11, 19)
      ..close();

    final brand = AppColors.brandGradient.createShader(rect);

    canvas.drawPath(
      shield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1E2D), AppColors.bg],
        ).createShader(rect),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeJoin = StrokeJoin.round
        ..shader = brand,
    );

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = brand;
    canvas.drawCircle(const Offset(46, 46), 15, stroke);
    canvas.drawLine(const Offset(57, 57), const Offset(70, 70), stroke);

    final check = Path()
      ..moveTo(39, 46)
      ..lineTo(44.5, 51.5)
      ..lineTo(54, 40);
    canvas.drawPath(
      check,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
