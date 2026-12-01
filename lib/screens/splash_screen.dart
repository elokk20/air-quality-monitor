import 'dart:math' as math;

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const background = Color(0xFFEBF3FC);
  static const primary = Color(0xFF004AC6);
  static const secondary = Color(0xFF0060AC);
  static const muted = Color(0xFF64748B);

  late final AnimationController _progressController;
  late final AnimationController _floatController;
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;

  late final Animation<double> _progressAnimation;
  late final Animation<double> _floatAnimation;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _floatAnimation = Tween<double>(
      begin: 0,
      end: 8,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.03,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _floatController.repeat(reverse: true);
    _orbitController.repeat();
    _pulseController.repeat(reverse: true);

    _progressController.forward().whenComplete(() {
      if (!mounted) return;
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _floatController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: _AmbientBackground(),
                ),
                SizedBox(
                  width: double.infinity,
                  height: constraints.maxHeight,
                  child: Column(
                    children: [
                      Expanded(
                        child: _centerContent(),
                      ),
                      _bottomContent(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }


  Widget _centerContent() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _heroLogo(),
          const SizedBox(height: 34),
          _brandIdentity(),
        ],
      ),
    );
  }

  Widget _heroLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _floatAnimation,
        _orbitController,
        _pulseAnimation,
      ]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_floatAnimation.value),
          child: SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          primary.withValues(alpha: 0.24),
                          secondary.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: _orbitController.value * 2 * math.pi,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF3988E8)
                            .withValues(alpha: 0.17),
                        width: 1,
                      ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: -_orbitController.value * 2 * math.pi,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF38BDF8)
                            .withValues(alpha: 0.24),
                        width: 1,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _DashedCirclePainter(),
                    ),
                  ),
                ),
                _logoTile(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _logoTile() {
    return Container(
      width: 132,
      height: 132,
      padding: const EdgeInsets.all(12),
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
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.16),
            blurRadius: 35,
            offset: const Offset(0, 15),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.8),
            blurRadius: 12,
            offset: const Offset(-5, -5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 5,
            right: 8,
            child: Container(
              width: 27,
              height: 27,
              decoration: const BoxDecoration(
                color: Color(0xFFFBBF24),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wb_sunny_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
          ),
          const Icon(
            Icons.cloud_rounded,
            size: 75,
            color: Color(0xFF3988E8),
          ),
          Positioned(
            bottom: 14,
            child: CustomPaint(
              size: const Size(55, 22),
              painter: _AirFlowPainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brandIdentity() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [
                Color(0xFF0F172A),
                Color(0xFF004AC6),
                Color(0xFF0F172A),
              ],
            ).createShader(bounds);
          },
          child: const Text(
            'AETHER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 7,
              height: 1,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Smart Air Quality Monitor',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF475569),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Breathe Purity, Live Well',
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _bottomContent() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: 34,
        top: 20,
      ),
      child: SizedBox(
        width: 260,
        child: AnimatedBuilder(
          animation: _progressAnimation,
          builder: (context, child) {
            return Column(
              children: [
                Container(
                  height: 8,
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _progressAnimation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [
                              secondary,
                              primary,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.35),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Preparing your atmosphere...',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 150,
          left: -100,
          child: _glow(
            300,
            const Color(0xFF60A5FA).withValues(alpha: 0.17),
          ),
        ),
        Positioned(
          top: 230,
          right: -110,
          child: _glow(
            280,
            const Color(0xFF22D3EE).withValues(alpha: 0.13),
          ),
        ),
        Positioned(
          bottom: 80,
          left: 50,
          child: _glow(
            180,
            const Color(0xFF34D399).withValues(alpha: 0.09),
          ),
        ),
      ],
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = size.width / 2;

    final paint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const dashCount = 36;
    const dashAngle = 0.055;

    for (var i = 0; i < dashCount; i++) {
      final startAngle = i * 2 * math.pi / dashCount;

      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        startAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _AirFlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0060AC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final paths = [
      Path()
        ..moveTo(5, 5)
        ..cubicTo(15, 0, 22, 0, 27, 5),
      Path()
        ..moveTo(13, 12)
        ..cubicTo(22, 7, 32, 7, 40, 12),
      Path()
        ..moveTo(23, 19)
        ..cubicTo(30, 15, 38, 15, 48, 19),
    ];

    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
