
import 'dart:math' as math;

import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.onGetStarted,
  });

  final VoidCallback? onGetStarted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _floatController;
  late final AnimationController _pulseController;

  int _currentIndex = 0;

  static const Color primary = Color(0xFF004AC6);
  static const Color primaryContainer = Color(0xFF2563EB);
  static const Color background = Color(0xFFEBF3FC);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color green = Color(0xFF10B981);

  @override
  void initState() {
    super.initState();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleStart() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % 3;
    });

    widget.onGetStarted?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      _buildIntroduction(),

                      const SizedBox(height: 12),

                      _buildAtmosphereIllustration(),

                      const SizedBox(height: 4),

                      _buildFeatureCard(),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cek kualitas udara di sekitarmu',
            style: TextStyle(
              fontSize: 28,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pantau kondisi udara kota dan kenali polutan '
            'yang perlu diperhatikan.',
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAtmosphereIllustration() {
    return SizedBox(
      height: 270,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _orbitController,
          _floatController,
          _pulseController,
        ]),
        builder: (context, child) {
          final floatOffset =
              math.sin(_floatController.value * math.pi) * 8;

          final pulseScale =
              1 + (math.sin(_pulseController.value * math.pi) * 0.03);

          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFBFDBFE).withOpacity(0.35),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF93C5FD).withOpacity(0.25),
                      blurRadius: 55,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),

              Transform.rotate(
                angle: _orbitController.value * 2 * math.pi,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primary.withOpacity(0.22),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -6,
                        left: 112,
                        child: _orbitDot(
                          13,
                          primary,
                        ),
                      ),
                      Positioned(
                        bottom: -4,
                        left: 115,
                        child: _orbitDot(
                          10,
                          const Color(0xFF64A8FE),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Transform.rotate(
                angle: -_orbitController.value * 2 * math.pi,
                child: Container(
                  width: 205,
                  height: 205,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1D5789).withOpacity(0.2),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _orbitDot(
                      12,
                      green,
                    ),
                  ),
                ),
              ),

              Transform.translate(
                offset: Offset(0, floatOffset),
                child: Transform.scale(
                  scale: pulseScale,
                  child: _buildGlobe(),
                ),
              ),

              Positioned(
                top: 20,
                right: 0,
                child: _floatingBadge(
                  icon: Icons.circle,
                  label: 'AQI 1 • Bersih',
                  color: green,
                  backgroundColor: Colors.white,
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                child: _floatingBadge(
                  icon: Icons.air_rounded,
                  label: 'Udara Segar',
                  color: primary,
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _orbitDot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 10,
          ),
        ],
      ),
    );
  }

  Widget _buildGlobe() {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF2563EB),
            Color(0xFF60A5FA),
            Color(0xFFBFDBFE),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.3),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: CustomPaint(
              size: const Size(180, 180),
              painter: _AtmospherePainter(),
            ),
          ),

          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.92),
              border: Border.all(
                color: Colors.white,
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.15),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.eco_rounded,
                  color: green,
                  size: 36,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _smallDot(),
                    const SizedBox(width: 4),
                    const Text(
                      'CLEAN',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _smallDot(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallDot() {
    return Container(
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: primary,
      ),
    );
  }

  Widget _floatingBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.96),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.10),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildPageIndicator(),

          const SizedBox(height: 24),

          _buildFeatureItem(
            icon: Icons.analytics_rounded,
            title: 'Informasi Kualitas Udara',
            description:
                'Data indeks kualitas udara kota pilihanmu '
                'secara real-time.',
            iconText: 'AQI',
            backgroundColor: const Color(0xFFDBE1FF),
            iconColor: primary,
          ),

          const SizedBox(height: 20),

          _buildFeatureItem(
            icon: Icons.grain_rounded,
            title: 'Detail Polutan Udara',
            description:
                'Pantau konsentrasi PM2.5, PM10, CO, '
                'hingga SO₂ secara komprehensif.',
            backgroundColor: const Color(0xFFECFDF5),
            iconColor: green,
          ),

          const SizedBox(height: 20),

          _buildFeatureItem(
            icon: Icons.travel_explore_rounded,
            title: 'Pencarian Kota Cepat',
            description:
                'Temukan kondisi udara kota di seluruh '
                'dunia dengan mudah dan presisi.',
            backgroundColor: const Color(0xFFDEE8FF),
            iconColor: const Color(0xFF0060AC),
          ),

          const SizedBox(height: 26),

          _buildStartButton(),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) {
          final isActive = index == _currentIndex;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: isActive ? 24 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isActive
                  ? primary
                  : const Color(0xFFC3C6D7).withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required Color backgroundColor,
    required Color iconColor,
    String? iconText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(15),
          ),
          alignment: Alignment.center,
          child: iconText != null
              ? Text(
                  iconText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                  ),
                )
              : Icon(
                  icon,
                  color: iconColor,
                  size: 23,
                ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _handleStart,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: Colors.white,
          elevation: 5,
          shadowColor: primaryContainer.withOpacity(0.3),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 28),
            const Expanded(
              child: Center(
                child: Text(
                  'Mulai Sekarang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.18);

    final firstWave = Path()
      ..moveTo(-10, size.height * 0.58)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.42,
        size.width * 0.45,
        size.height * 0.72,
        size.width * 0.68,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.85,
        size.height * 0.43,
        size.width * 0.95,
        size.height * 0.65,
        size.width + 10,
        size.height * 0.52,
      )
      ..lineTo(size.width + 10, size.height + 10)
      ..lineTo(-10, size.height + 10)
      ..close();

    canvas.drawPath(firstWave, paint);

    paint.color = Colors.white.withOpacity(0.24);

    final secondWave = Path()
      ..moveTo(-10, size.height * 0.70)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.58,
        size.width * 0.48,
        size.height * 0.82,
        size.width * 0.70,
        size.height * 0.68,
      )
      ..cubicTo(
        size.width * 0.85,
        size.height * 0.59,
        size.width * 0.95,
        size.height * 0.75,
        size.width + 10,
        size.height * 0.66,
      )
      ..lineTo(size.width + 10, size.height + 10)
      ..lineTo(-10, size.height + 10)
      ..close();

    canvas.drawPath(secondWave, paint);

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final linePath = Path()
      ..moveTo(size.width * 0.15, size.height * 0.35)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.24,
        size.width * 0.55,
        size.height * 0.43,
        size.width * 0.85,
        size.height * 0.32,
      );

    canvas.drawPath(linePath, linePaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.32)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.33, size.height * 0.23),
        width: 65,
        height: 27,
      ),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
