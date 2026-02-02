import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/bottom_navigation/base_nav_screen.dart';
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
    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();

    /// onboarding flag
    final onboardingDone = prefs.getBool('onboarding_done') ?? false;

   

    /// member data
    final memberDataString = prefs.getString('member_data');

    String? memberId;

    if (memberDataString != null) {
      try {
        final Map<String, dynamic> memberJson =
            jsonDecode(memberDataString);
        memberId =
            memberJson['response']?['data']?['member_id'];
      } catch (_) {
        memberId = null;
      }
    }

    /// ---- NAVIGATION LOGIC ----
    if (!onboardingDone) {
      // First time user → onboarding
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PostJob()),
      );
    } else if (memberId != null && memberId.isNotEmpty) {
      // Logged-in user → dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const BaseNavScreen(initialIndex: 0),
        ),
      );
    } else {
      // Onboarding done but not logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
      );
    }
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
            child: FadeTransition(
              opacity: _opacity,
              child: Transform.translate(
                offset: Offset(0, _translateY.value),
                child: Image.asset(
                  'assets/images/Upwrkz Logo.gif',
                  width: 300,
                  gaplessPlayback: true,
                ),
              ),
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

/* ---------------- GRID ---------------- */

class GridPainter extends CustomPainter {
  final double t;
  GridPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFEAF7EC);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..strokeWidth = 1;

    const double gridSize = 40;
    final double offsetY = (t * gridSize) % gridSize;

    for (double y = -gridSize; y <= size.height + gridSize; y += gridSize) {
      canvas.drawLine(
        Offset(0, y + offsetY),
        Offset(size.width, y + offsetY),
        gridPaint,
      );
    }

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
