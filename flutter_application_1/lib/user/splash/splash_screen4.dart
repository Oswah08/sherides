import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'splash_screen3.dart';
import '../../driver/screens/get_started_screen.dart';

class SplashScreen4 extends StatelessWidget {
  const SplashScreen4({super.key});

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
                    pageBuilder: (_, __, ___) => const SplashScreen3(),
                    transitionsBuilder: (_, animation, __, child) =>
                        SlideTransition(
                      position: Tween(
                              begin: const Offset(-1.0, 0.0),
                              end: Offset.zero)
                          .animate(animation),
                      child: child,
                    ),
                    transitionDuration: const Duration(milliseconds: 800),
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
                        'assets/moving_location.json',
                        width: 320,
                        height: 320,
                        repeat: true,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.location_on,
                            size: 100,
                            color: Color(0xFF6C0A5A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Track Your Location",
                    style: TextStyle(
                      color: Color(0xFF6C0A5A),
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: AnimatedTextKit(
                      animatedTexts: [
                        TypewriterAnimatedText(
                          "Easily track your ride in real-time and enjoy a stress-free ride.",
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
                  const SizedBox(height: 10),
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _dot(false),
                      const SizedBox(width: 4),
                      _dot(false),
                      const SizedBox(width: 4),
                      _dot(true),
                    ],
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const GetStartedScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C0A5A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('Get Started',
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