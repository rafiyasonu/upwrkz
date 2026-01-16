import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/introduction/presentation/pages/post_job.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _translateY;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _translateY = Tween<double>(begin: 10.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    // ✅ Navigate after 2–3 seconds
    _goToOnboarding();
  }
  void _goToOnboarding() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const PostJob(),
        ),
      );
    });
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),

          Center(
            child: Image.asset(
              'assets/images/Upwrkz Logo.gif',
              width: 300,
              gaplessPlayback: true,
            ),
          ),

          Positioned(
            bottom: -80,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                'assets/images/splas_text.gif',
                width: 200,
                gaplessPlayback: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

/* ---------------- BACKGROUND ---------------- */

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({Key? key}) : super(key: key);

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return SizedBox.expand(
          child: CustomPaint(
            painter: GridPainter(_controller.value),
          ),
        );
      },
    );
  }

}

/* ---------------- GRID + SPARKLES ---------------- */

class GridPainter extends CustomPainter {
  final double t;
  GridPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // 1️⃣ Background color
    final bgPaint = Paint()
      ..color = const Color(0xFFEAF7EC);

    canvas.drawRect(
      Offset.zero & size,
      bgPaint,
    );

    // 2️⃣ Grid paint
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..strokeWidth = 1;

    const double gridSize = 40;
    final double offsetY = (t * gridSize) % gridSize;

    // Horizontal lines
    for (double y = -gridSize; y <= size.height + gridSize; y += gridSize) {
      canvas.drawLine(
        Offset(0, y + offsetY),
        Offset(size.width, y + offsetY),
        gridPaint,
      );
    }

    // Vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) => true;
}

