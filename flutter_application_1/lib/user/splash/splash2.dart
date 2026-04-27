import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'splash_screen3.dart';
import '../../driver/screens/get_started_screen.dart';

class SplashScreen2 extends StatefulWidget {
  const SplashScreen2({super.key});

  @override
  State<SplashScreen2> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2> {
  bool _showDescription = false;
  bool _showSecondAnimation = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showDescription = true);
    });
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _showSecondAnimation = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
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
                  // Circle with animations
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF6C0A5A).withOpacity(0.1),
                    ),
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 600),
                            opacity: _showSecondAnimation ? 0.0 : 1.0,
                            child: SizedBox(
                              width: 320,
                              height: 320,
                              child: Lottie.asset(
                                'assets/girl travel walk cycle.json',
                                repeat: false,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.person,
                                    size: 100,
                                    color: Color(0xFF6C0A5A)),
                              ),
                            ),
                          ),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 700),
                            opacity: _showSecondAnimation ? 1.0 : 0.0,
                            child: Transform.scale(
                              scale: 1.5,
                              child: Lottie.asset(
                                'assets/Man waiting car.json',
                                repeat: true,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.directions_car,
                                    size: 100,
                                    color: Color(0xFF6C0A5A)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Your Ride, Your Comfort",
                    style: TextStyle(
                      color: Color(0xFF6C0A5A),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 700),
                    opacity: _showDescription ? 1.0 : 0.0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: AnimatedTextKit(
                        isRepeatingAnimation: false,
                        animatedTexts: [
                          TypewriterAnimatedText(
                            "Experience a smarter, safer, and more comfortable journey with SheRide.",
                            textStyle: const TextStyle(
                              color: Color(0xFF6C0A5A),
                              fontSize: 15,
                              height: 1.5,
                            ),
                            speed: const Duration(milliseconds: 40),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _dot(true),
                      const SizedBox(width: 4),
                      _dot(false),
                      const SizedBox(width: 4),
                      _dot(false),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const SplashScreen3(),
                        transitionsBuilder: (_, animation, __, child) =>
                            SlideTransition(
                          position: Tween(
                                  begin: const Offset(1.0, 0.0),
                                  end: Offset.zero)
                              .animate(animation),
                          child: child,
                        ),
                        transitionDuration:
                            const Duration(milliseconds: 800),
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