// lib/modules/splash/splash_blink_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashBlinkView extends StatefulWidget {
  const SplashBlinkView({super.key});
  @override
  State<SplashBlinkView> createState() => _SplashBlinkViewState();
}

class _SplashBlinkViewState extends State<SplashBlinkView>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _blink; // 1.0 (normal) -> 0.2 (blink) -> 1.0
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));

    _fade = CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.0, 0.5, curve: Curves.easeOut));
    _scale = Tween(begin: .92, end: 1.0).animate(_fade);

    _blink = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 25), // ثابت بالبداية
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: .2)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 10),
      TweenSequenceItem(
          tween: Tween(begin: .2, end: 1.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
    ]).animate(_ctrl);

    _slideUp = Tween<Offset>(begin: const Offset(0, .15), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic)));

    _ctrl.forward().whenComplete(() => Get.offAllNamed('/onboarding'));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [Color(0xFFEFF6FF), Color(0xFFF7F8FA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      AnimatedBuilder(
                        animation: _blink,
                        builder: (_, __) {
                          return Transform.scale(
                            scaleY: _blink.value, // رمشة = ضغط رأسي
                            child: Image.asset(
                                'assets/images/ruya_eye-removebg-preview.png',
                                width: 175),
                          );
                        },
                      ),
                      SlideTransition(
                        position: _slideUp,
                        child: Image.asset(
                            'assets/images/ruya_wordmark-removebg-preview.png',
                            width: 200),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
