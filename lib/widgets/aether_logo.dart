import 'package:flutter/material.dart';

class AetherLogo extends StatelessWidget {
  const AetherLogo({
    super.key,
    this.size = 48,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.09),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF4F8FF),
            Color(0xFFE6F0FF),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: size * 0.015,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.12),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.04,
            right: size * 0.06,
            child: Container(
              width: size * 0.205,
              height: size * 0.205,
              decoration: const BoxDecoration(
                color: Color(0xFFFBBF24),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wb_sunny_rounded,
                color: Colors.white,
                size: size * 0.13,
              ),
            ),
          ),
          Icon(
            Icons.cloud_rounded,
            size: size * 0.57,
            color: const Color(0xFF3988E8),
          ),
          Positioned(
            bottom: size * 0.105,
            child: CustomPaint(
              size: Size(size * 0.42, size * 0.17),
              painter: _AirFlowPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AirFlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0060AC)
      ..strokeWidth = size.height * 0.09
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paths = [
      Path()
        ..moveTo(0, size.height * 0.25)
        ..quadraticBezierTo(
          size.width * 0.25,
          size.height * 0.05,
          size.width * 0.48,
          size.height * 0.25,
        ),
      Path()
        ..moveTo(size.width * 0.18, size.height * 0.55)
        ..quadraticBezierTo(
          size.width * 0.48,
          size.height * 0.35,
          size.width * 0.75,
          size.height * 0.55,
        ),
      Path()
        ..moveTo(size.width * 0.38, size.height * 0.85)
        ..quadraticBezierTo(
          size.width * 0.65,
          size.height * 0.65,
          size.width,
          size.height * 0.85,
        ),
    ];

    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
