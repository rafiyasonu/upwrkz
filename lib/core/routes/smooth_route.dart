import 'package:flutter/material.dart';

Route smoothRoute(Widget page) {
  return PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final isReverse = animation.status == AnimationStatus.reverse;

      if (isReverse) {
        return FadeTransition(opacity: animation, child: child);
      }

      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;

      final slideTween = Tween(
        begin: begin,
        end: end,
      ).chain(CurveTween(curve: Curves.easeOut));

      return SlideTransition(
        position: animation.drive(slideTween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

Route slideLeftToRightRoute(Widget page) {
  return PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      const begin = Offset(-1.0, 0.0);
      const end = Offset.zero;

      final slideTween = Tween(
        begin: begin,
        end: end,
      ).chain(CurveTween(curve: Curves.easeOutQuart));

      return SlideTransition(
        position: animation.drive(slideTween),
        child: child,
      );
    },
  );
}
