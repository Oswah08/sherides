import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'splash2.dart';
import 'splash_screen4.dart';
import '../../driver/screens/get_started_screen.dart';

class SplashScreen3 extends StatefulWidget {
  const SplashScreen3({super.key});

  @override
  State<SplashScreen3> createState() => _SplashScreen3State();
}

class _SplashScreen3State extends State<SplashScreen3>
    with TickerProviderStateMixin {
  bool _showTypewriter = false;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(seconds: 1));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _showTypewriter = true);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Back button
            Positioned(
              top: 20,
              left: 20,
              child: IconButton(
                icon: const Icon(Icons.arrow_back,
                    color: Color(0xFF6C0A5A), size: 28),
                onPressed: () => Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const SplashScreen2(),
                    transitionsBuilder: (_, animation, __, child) =>
                        SlideTransition(
                      position: Tween(
                              begin: const Offset(-1.0, 0.0),
                              end: Offset.zero)
                          .animate(animation),
                      child: child,
                    ),
                    transitionDuration: const Duration(milliseconds: 500),
                  ),
                ),
              ),
            ),
            // Skip button
            Positioned(
              top: 20,
              right: 20,
              child: TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const GetStartedScreen()),
                ),
                child: const Text('Skip',
                    style: TextStyle(
                        color: Color(0xFF6C0A5A),
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
            ),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF6C0A5A).withOpacity(0.1),
                        ),
                      ),
                      Lottie.asset(
                        'assets/taxi app.json',
                        width: 300,
                        height: 300,
                        fit: BoxFit.cover,
                        repeat: true,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.local_taxi,
                            size: 100,
                            color: Color(0xFF6C0A5A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Text(
                      "Book Your Ride",
                      style: TextStyle(
                        color: Color(0xFF6C0A5A),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_showTypewriter)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: AnimatedTextKit(
                        animatedTexts: [
                          TypewriterAnimatedText(
                            "Easily track your ride in real-time and enjoy a truly stress-free ride.",
                            textStyle: const TextStyle(
                              color: Color(0xFF6C0A5A),
                              fontSize: 16,
                              height: 1.6,
                            ),
                            speed: const Duration(milliseconds: 50),
                          ),
                        ],
                        totalRepeatCount: 1,
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _dot(false),
                      const SizedBox(width: 6),
                      _dot(true),
                      const SizedBox(width: 6),
                      _dot(false),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const SplashScreen4(),
                        transitionsBuilder: (_, animation, __, child) =>
                            SlideTransition(
                          position: Tween(
                                  begin: const Offset(1.0, 0.0),
                                  end: Offset.zero)
                              .animate(animation),
                          child: child,
                        ),
                        transitionDuration: const Duration(milliseconds: 500),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C0A5A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('Next',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(bool active) => Container(
        width: active ? 14 : 10,
        height: active ? 14 : 10,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF6C0A5A)
              : const Color(0xFF6C0A5A).withOpacity(0.5),
          shape: BoxShape.circle,
        ),
      );
}