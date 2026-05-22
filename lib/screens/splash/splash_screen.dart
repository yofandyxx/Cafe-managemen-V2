import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:scms_pro/core/theme/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeOutAnimation;
  late Animation<double> _spreadAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _navigateToHome();
  }

  void _initAnimations() {
    // Animation Controller (durasi total 2.5 detik)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Scale Animation: dari kecil (0.5) -> besar (1.5) -> kembali (1.0)
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    // Fade Out Animation untuk logo (setelah scale selesai)
    _fadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );

    // Spread Animation untuk efek menyebar
    _spreadAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutQuart),
      ),
    );

    // Mulai animasi
    _controller.forward();
  }

  void _navigateToHome() {
    _navigationTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              // Background gradient yang berubah saat animasi
              Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.5 + (_spreadAnimation.value * 1.5),
                    colors: [
                      AppColors.emerald,
                      AppColors.navy,
                      AppColors.navyDark,
                    ],
                    stops: const [0.3, 0.7, 1.0],
                  ),
                ),
              ),

              // Efek spread/particles (lingkaran-lingkaran yang menyebar)
              ...List.generate(12, (index) {
                final angle = (index * 30) * (3.14159 / 180);
                final distance = _spreadAnimation.value * 500;
                final dx = distance * math.cos(angle);
                final dy = distance * math.sin(angle);

                return Positioned(
                  left: MediaQuery.of(context).size.width / 2 + dx - 15,
                  top: MediaQuery.of(context).size.height / 2 + dy - 15,
                  child: Opacity(
                    opacity: _spreadAnimation.value *
                        (1 - _spreadAnimation.value) *
                        3,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),

              // Efek spread square (kotak-kotak yang menyebar)
              ...List.generate(8, (index) {
                final angle = (index * 45 + 15) * (3.14159 / 180);
                final distance = _spreadAnimation.value * 600;
                final dx = distance * math.cos(angle);
                final dy = distance * math.sin(angle);

                return Positioned(
                  left: MediaQuery.of(context).size.width / 2 + dx - 10,
                  top: MediaQuery.of(context).size.height / 2 + dy - 10,
                  child: Opacity(
                    opacity: _spreadAnimation.value *
                        (1 - _spreadAnimation.value) *
                        2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                );
              }),

              // Logo Container dengan animasi
              Center(
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _fadeOutAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.coffee,
                              size: 80,
                              color: AppColors.emerald,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Teks dengan animasi fade out
              Positioned(
                bottom: 80,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _fadeOutAnimation.value,
                  child: Column(
                    children: [
                      Text(
                        'SCMS PRO',
                        style: TextStyle(
                          fontSize: 24 - (_spreadAnimation.value * 10),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Smart Cafe Management System',
                        style: TextStyle(
                          fontSize: 12 - (_spreadAnimation.value * 5),
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Loading indicator di bagian bawah (opsional)
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: Opacity(
                    opacity: _spreadAnimation.value > 0.7 ? 0.0 : 1.0,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withOpacity(0.7),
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
}
