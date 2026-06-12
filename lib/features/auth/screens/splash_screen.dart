import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _rotateController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _pulseAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();

    // Logo entrance animation (scale + fade)
    _logoController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Interval(0.0, 0.4, curve: Curves.easeOut)),
    );

    // Subtle rotation on entrance
    _rotateController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    // Continuous pulse glow effect
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1800),
      vsync: this,
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Text animation (delayed)
    _textController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    // Start animations in sequence
    _logoController.forward();
    _rotateController.forward();

    Future.delayed(Duration(milliseconds: 600), () {
      if (mounted) _textController.forward();
    });

    // Start pulsing after logo settles
    Future.delayed(Duration(milliseconds: 1200), () {
      if (mounted) _pulseController.repeat(reverse: true);
    });

    // Navigate after splash
    Future.delayed(AppConstants.splashDuration, () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppConstants.loginRoute);
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF001B48),
              Color(0xFF02457A),
              Color(0xFF0052A5),
              Color(0xFF02457A),
              Color(0xFF001B48),
            ],
            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo with animations
              AnimatedBuilder(
                animation: Listenable.merge([_logoController, _pulseController, _rotateController]),
                builder: (context, child) {
                  final rotateValue = CurvedAnimation(
                    parent: _rotateController,
                    curve: Curves.easeOutBack,
                  ).value;
                  // Subtle Y-axis 3D rotation on entrance only
                  final rotationAngle = (1.0 - rotateValue) * pi * 0.5;

                  return Opacity(
                    opacity: _logoFade.value,
                    child: Transform.scale(
                      scale: _logoScale.value * (_pulseController.isAnimating ? _pulseAnim.value : 1.0),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(rotationAngle),
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(
                                  0.08 + (_pulseController.isAnimating ? _glowAnim.value * 0.12 : 0.0),
                                ),
                                blurRadius: 40 + (_pulseController.isAnimating ? _glowAnim.value * 20 : 0),
                                spreadRadius: 5 + (_pulseController.isAnimating ? _glowAnim.value * 8 : 0),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/mk_logo_dark.png',
                            width: 130,
                            height: 130,
                            fit: BoxFit.contain,
                            color: Colors.white,
                            colorBlendMode: BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 28),
              // App name with slide animation
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        'MitraKarya',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        AppConstants.appTagline,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.6),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
