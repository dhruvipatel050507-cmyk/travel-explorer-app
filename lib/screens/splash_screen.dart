import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _scale = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    _timer = Timer(
      const Duration(seconds: 3),
      _openLogin,
    );
  }

  void _openLogin() {
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/login',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final desktop = width >= 900;
          final tablet = width >= 600 && width < 900;

          return Stack(
            children: [
              // Top decorative circle
              Positioned(
                top: desktop ? -230 : -150,
                right: desktop ? -170 : -110,
                child: _DecorativeCircle(
                  size: desktop ? 560 : 360,
                  borderColor: AppTheme.gold.withOpacity(0.18),
                ),
              ),

              // Bottom decorative circle
              Positioned(
                bottom: desktop ? -250 : -170,
                left: desktop ? -180 : -120,
                child: _DecorativeCircle(
                  size: desktop ? 500 : 340,
                  borderColor: AppTheme.navy.withOpacity(0.07),
                ),
              ),

              // Soft background glow
              Positioned(
                top: desktop ? 120 : 70,
                left: desktop ? 100 : 30,
                child: Container(
                  width: desktop ? 220 : 150,
                  height: desktop ? 220 : 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.softGold.withOpacity(0.16),
                  ),
                ),
              ),

              // Second background glow
              Positioned(
                bottom: desktop ? 90 : 60,
                right: desktop ? 120 : 35,
                child: Container(
                  width: desktop ? 170 : 120,
                  height: desktop ? 170 : 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.tealSoft.withOpacity(0.55),
                  ),
                ),
              ),

              // Top brand label
              Positioned(
                top: 22,
                left: 24,
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'TRAVEL EXPLORER',
                      style: GoogleFonts.manrope(
                        color: AppTheme.navy.withOpacity(0.55),
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom year
              Positioned(
                right: 24,
                bottom: 22,
                child: Text(
                  '2026',
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey.withOpacity(0.5),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
              ),

              // Main content
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: desktop
                          ? 40
                          : tablet
                          ? 32
                          : 22,
                      vertical: 32,
                    ),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return FadeTransition(
                          opacity: _fade,
                          child: SlideTransition(
                            position: _slide,
                            child: ScaleTransition(
                              scale: _scale,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: desktop ? 700 : 560,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildBrand(
                              desktop: desktop,
                              tablet: tablet,
                            ),

                            SizedBox(
                              height: desktop ? 44 : 34,
                            ),

                            // Gold divider
                            Container(
                              width: 52,
                              height: 2,
                              decoration: BoxDecoration(
                                color: AppTheme.gold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            SizedBox(
                              height: desktop ? 28 : 22,
                            ),

                            // Main heading
                            Text(
                              'YOUR JOURNEY\nSTARTS HERE.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.playfairDisplay(
                                color: AppTheme.navy,
                                fontSize: desktop
                                    ? 54
                                    : tablet
                                    ? 46
                                    : 37,
                                height: 1.08,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.5,
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Description
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 540,
                              ),
                              child: Text(
                                'Discover remarkable destinations, beautiful '
                                    'stays and thoughtfully selected experiences — '
                                    'all in one place.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  color: AppTheme.grey,
                                  fontSize: desktop ? 14 : 12.5,
                                  height: 1.75,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            SizedBox(
                              height: desktop ? 42 : 34,
                            ),

                            // Loading
                            const _LoadingLine(),

                            SizedBox(
                              height: desktop ? 34 : 26,
                            ),

                            Text(
                              'EXPLORE  •  EXPERIENCE  •  REMEMBER',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(
                                color: AppTheme.grey.withOpacity(0.65),
                                fontSize: desktop ? 8.5 : 7.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrand({
    required bool desktop,
    required bool tablet,
  }) {
    final logoSize = desktop
        ? 96.0
        : tablet
        ? 88.0
        : 80.0;

    return Column(
      children: [
        // Main logo container
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(
              desktop ? 30 : 26,
            ),
            border: Border.all(
              color: AppTheme.lightGrey,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withOpacity(0.08),
                blurRadius: 35,
                offset: const Offset(0, 18),
              ),
              BoxShadow(
                color: AppTheme.gold.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer gold circle
              Container(
                width: logoSize * 0.66,
                height: logoSize * 0.66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.cream,
                  border: Border.all(
                    color: AppTheme.gold,
                    width: 1.5,
                  ),
                ),
              ),

              // Inner navy circle
              Container(
                width: logoSize * 0.46,
                height: logoSize * 0.46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.navy,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.navy.withOpacity(0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.explore_rounded,
                  color: AppTheme.softGold,
                  size: desktop ? 34 : 30,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Small brand text
        Text(
          'TRAVEL',
          style: GoogleFonts.manrope(
            color: AppTheme.gold,
            fontSize: desktop ? 10 : 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 4.2,
          ),
        ),

        const SizedBox(height: 2),

        // Brand name
        Text(
          'Explorer',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.navy,
            fontSize: desktop ? 34 : 30,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  final double size;
  final Color borderColor;

  const _DecorativeCircle({
    required this.size,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor,
          width: 1.2,
        ),
      ),
    );
  }
}

class _LoadingLine extends StatelessWidget {
  const _LoadingLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: 1,
              ),
              duration: const Duration(
                milliseconds: 2300,
              ),
              builder: (
                  context,
                  value,
                  child,
                  ) {
                return Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.lightGrey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.gold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'PREPARING YOUR EXPERIENCE',
            style: GoogleFonts.manrope(
              color: AppTheme.grey.withOpacity(0.58),
              fontSize: 7.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}