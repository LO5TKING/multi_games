import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:multi_game/core/theme/app_theme.dart';
import 'package:multi_game/features/home/view/home_screen.dart';

/// Animated cosmic-arcade splash screen showcasing the app logo before
/// transitioning into [HomeScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.displayDuration = const Duration(milliseconds: 2400),
  });

  final Duration displayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoTilt;
  late final Animation<double> _shimmerProgress;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.58, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _logoTilt = Tween<double>(begin: 0.45, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _shimmerProgress = Tween<double>(begin: -0.6, end: 1.6).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeInOut),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.42, 0.82, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.42, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _navigationTimer = Timer(widget.displayDuration, _goToHome);
  }

  void _goToHome() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (_, animation, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Deep cosmic radial backdrop.
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.15),
                radius: 1.15,
                colors: [
                  Color(0xFF221A5E),
                  AppTheme.background,
                  AppTheme.backgroundDeep,
                ],
              ),
            ),
          ),

          // Ambient orbiting stars & neon particles.
          AnimatedBuilder(
            animation: _orbitController,
            builder: (context, _) {
              return CustomPaint(
                painter: _CosmicParticlesPainter(
                  progress: _orbitController.value,
                ),
              );
            },
          ),

          // Centerpiece logo + orbiting rings + title.
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                SizedBox(
                  width: 250,
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulsing neon aura behind the icon.
                      AnimatedBuilder(
                        animation: Listenable.merge(
                          [_pulseController, _entranceController],
                        ),
                        builder: (context, _) {
                          final pulse = 0.85 + (_pulseController.value * 0.2);
                          return Opacity(
                            opacity: _logoOpacity.value * 0.75,
                            child: Transform.scale(
                              scale: _logoScale.value * pulse,
                              child: Container(
                                width: 176,
                                height: 176,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(42),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.neonMagenta
                                          .withValues(alpha: 0.55),
                                      blurRadius: 48,
                                      spreadRadius: 6,
                                      offset: const Offset(-10, -4),
                                    ),
                                    BoxShadow(
                                      color: AppTheme.electricBlue
                                          .withValues(alpha: 0.55),
                                      blurRadius: 48,
                                      spreadRadius: 6,
                                      offset: const Offset(10, 6),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Dual counter-rotating neon energy rings.
                      AnimatedBuilder(
                        animation: Listenable.merge(
                          [_orbitController, _entranceController],
                        ),
                        builder: (context, _) {
                          return Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: CustomPaint(
                                size: const Size(242, 242),
                                painter: _OrbitRingsPainter(
                                  progress: _orbitController.value,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // 3D-tilt entrance + shimmer sweep on the app logo.
                      AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.002)
                                ..rotateY(_logoTilt.value)
                                ..rotateX(-_logoTilt.value * 0.45)
                                ..scaleByDouble(
                                  _logoScale.value,
                                  _logoScale.value,
                                  1.0,
                                  1.0,
                                ),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          width: 158,
                          height: 158,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(35),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/images/multi_games_logo.png',
                                  fit: BoxFit.cover,
                                ),
                                AnimatedBuilder(
                                  animation: _shimmerProgress,
                                  builder: (context, _) {
                                    final pos = _shimmerProgress.value;
                                    if (pos <= -0.5 || pos >= 1.5) {
                                      return const SizedBox.shrink();
                                    }
                                    return FractionalTranslation(
                                      translation: Offset(pos - 0.5, 0),
                                      child: Transform.rotate(
                                        angle: 0.45,
                                        child: Container(
                                          width: 60,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.white
                                                    .withValues(alpha: 0.0),
                                                Colors.white
                                                    .withValues(alpha: 0.35),
                                                Colors.white
                                                    .withValues(alpha: 0.0),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Animated title & tagline.
                FadeTransition(
                  opacity: _textOpacity,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppTheme.electricBlue,
                              Colors.white,
                              AppTheme.neonMagenta,
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            'MINI GAMES',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'OFFLINE ARCADE',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4.0,
                            color: AppTheme.textSecondary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 2),

                // Sleek animated loading bar at the bottom.
                FadeTransition(
                  opacity: _textOpacity,
                  child: SizedBox(
                    width: 140,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, _) {
                          final progress = Curves.easeInOut
                              .transform(_entranceController.value);
                          return Stack(
                            children: [
                              Container(
                                color: AppTheme.surfaceElevated,
                              ),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.neonMagenta,
                                        AppTheme.electricBlue,
                                        AppTheme.arcadeGold,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitRingsPainter extends CustomPainter {
  const _OrbitRingsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.48;
    final innerRadius = size.width * 0.42;

    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [
          Colors.transparent,
          AppTheme.electricBlue,
          Colors.transparent,
          AppTheme.neonMagenta,
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * 2 * math.pi);
    canvas.drawCircle(Offset.zero, outerRadius, outerPaint);
    canvas.restore();

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = AppTheme.arcadeGold.withValues(alpha: 0.45);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * 2 * math.pi * 1.3);
    const dashCount = 3;
    const sweep = math.pi * 0.35;
    for (var i = 0; i < dashCount; i++) {
      final start = i * (2 * math.pi / dashCount);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: innerRadius),
        start,
        sweep,
        false,
        innerPaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CosmicParticlesPainter extends CustomPainter {
  const _CosmicParticlesPainter({required this.progress});

  final double progress;

  static const List<({double angle, double radius, double size, Color color})>
      _particles = [
    (angle: 0.2, radius: 0.36, size: 3.0, color: AppTheme.electricBlue),
    (angle: 1.1, radius: 0.44, size: 2.5, color: AppTheme.neonMagenta),
    (angle: 2.0, radius: 0.32, size: 2.0, color: AppTheme.arcadeGold),
    (angle: 2.9, radius: 0.46, size: 3.2, color: AppTheme.electricBlue),
    (angle: 3.7, radius: 0.38, size: 2.2, color: AppTheme.neonGreen),
    (angle: 4.5, radius: 0.42, size: 2.8, color: AppTheme.neonMagenta),
    (angle: 5.3, radius: 0.34, size: 2.4, color: AppTheme.arcadeGold),
    (angle: 5.9, radius: 0.48, size: 2.0, color: Colors.white),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxDim = math.min(size.width, size.height);

    for (var i = 0; i < _particles.length; i++) {
      final p = _particles[i];
      final theta = p.angle + (progress * 2 * math.pi * (i.isEven ? 0.35 : -0.25));
      final dist = maxDim * p.radius;
      final offset = Offset(
        center.dx + math.cos(theta) * dist,
        center.dy + math.sin(theta) * dist,
      );
      final twinkle = 0.4 + 0.6 * ((math.sin(progress * 2 * math.pi + i) + 1) / 2);
      final paint = Paint()
        ..color = p.color.withValues(alpha: twinkle * 0.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(offset, p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
