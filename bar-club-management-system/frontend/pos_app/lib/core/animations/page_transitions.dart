import 'package:flutter/material.dart';

/// Custom page route with smooth Material 3 transitions
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;
  final TransitionType transitionType;

  SmoothPageRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 400),
    this.transitionType = TransitionType.fadeScale,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return _buildTransition(
              animation,
              secondaryAnimation,
              child,
              transitionType,
            );
          },
        );

  static Widget _buildTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
    TransitionType type,
  ) {
    switch (type) {
      case TransitionType.fadeScale:
        return _fadeScaleTransition(animation, secondaryAnimation, child);
      case TransitionType.slideUp:
        return _slideUpTransition(animation, secondaryAnimation, child);
      case TransitionType.slideRight:
        return _slideRightTransition(animation, secondaryAnimation, child);
      case TransitionType.fade:
        return _fadeTransition(animation, secondaryAnimation, child);
      case TransitionType.sharedAxis:
        return _sharedAxisTransition(animation, secondaryAnimation, child);
    }
  }

  static Widget _fadeScaleTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    return FadeTransition(
      opacity: curvedAnimation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1.0).animate(curvedAnimation),
        child: child,
      ),
    );
  }

  static Widget _slideUpTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.0, 0.08),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: FadeTransition(
        opacity: curvedAnimation,
        child: child,
      ),
    );
  }

  static Widget _slideRightTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    final secondaryCurvedAnimation = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.3, 0.0),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.3, 0.0),
        ).animate(secondaryCurvedAnimation),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: child,
        ),
      ),
    );
  }

  static Widget _fadeTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubicEmphasized,
      ),
      child: child,
    );
  }

  static Widget _sharedAxisTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    final secondaryCurvedAnimation = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeInOutCubicEmphasized,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.1, 0.0),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.1, 0.0),
        ).animate(secondaryCurvedAnimation),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curvedAnimation),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1.0, end: 0.0).animate(secondaryCurvedAnimation),
            child: child,
          ),
        ),
      ),
    );
  }
}

enum TransitionType {
  fadeScale,
  slideUp,
  slideRight,
  fade,
  sharedAxis,
}

/// Helper extension for easy navigation with smooth transitions
extension SmoothNavigation on BuildContext {
  Future<T?> pushSmooth<T>(
    Widget page, {
    TransitionType transition = TransitionType.fadeScale,
  }) {
    return Navigator.of(this).push<T>(
      SmoothPageRoute(
        page: page,
        transitionType: transition,
      ),
    );
  }

  Future<T?> pushReplacementSmooth<T>(
    Widget page, {
    TransitionType transition = TransitionType.fadeScale,
  }) {
    return Navigator.of(this).pushReplacement<T, void>(
      SmoothPageRoute(
        page: page,
        transitionType: transition,
      ),
    );
  }
}
