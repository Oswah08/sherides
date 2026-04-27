import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'particle.dart';
import 'particle_painter.dart';
import 'splash2.dart';
import '../screen/home.dart';
import '../../driver/screens/get_started_screen.dart';
import '../../driver/screens/role_selector_screen.dart';
import '../../driver/screens/driver_home_screen.dart';
import '../../driver/screens/document_verification_screen.dart';
import '../../driver/screens/pending_approval_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _backgroundController;
  late AnimationController _textController;
  late AnimationController _particlesController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _backgroundAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _logoRotationAnimation;
  late Animation<double> _textOpacityAnimation;

  final List<Particle> _particles = [];
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < 50; i++) {
      final List<Color> colors = [
        const Color(0xFFB4005A),
        const Color(0xFFE91E63),
        const Color(0xFF9C27B0),
        const Color(0xFF43A047),
        const Color(0xFF66BB6A),
        const Color(0xFFAD1457),
      ];

      _particles.add(
        Particle(
          position: Offset(
            math.Random().nextDouble() * 400 - 200,
            math.Random().nextDouble() * 400 - 200,
          ),
          color: colors[math.Random().nextInt(colors.length)].withOpacity(
            math.Random().nextDouble() * 0.4 + 0.6,
          ),
          size: math.Random().nextDouble() * 10 + 5,
          speed: math.Random().nextDouble() * 2 + 1,
        ),
      );
    }

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _particlesController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticInOut),
    );

    _logoRotationAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi)
        .animate(
          CurvedAnimation(
            parent: _logoController,
            curve: Curves.easeInOutCubic,
          ),
        );

    _backgroundAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    _textOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    _textSlideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _textController,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
          ),
        );

    _backgroundController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _logoController.forward();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      _textController.forward();
    });
    Future.delayed(const Duration(seconds: 5), () {
      _checkAuthenticationStatus();
    });
  }

  void _checkAuthenticationStatus() async {
    if (!mounted) return;

    User? currentUser = _auth.currentUser;

    if (currentUser == null) {
      // Not logged in → go to splash flow
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const SplashScreen2(),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 2000),
        ),
      );
      return;
    }

    // Logged in → check role in Firestore
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!mounted) return;

      if (!userDoc.exists) {
        // No role set → go to role selector
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
        );
        return;
      }

      final role = userDoc.data()?['role'] ?? '';

      if (role == 'driver') {
        // Check driver verification status
        final driverDoc = await FirebaseFirestore.instance
            .collection('drivers')
            .doc(currentUser.uid)
            .get();

        if (!mounted) return;

        if (!driverDoc.exists) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const DocumentVerificationScreen(),
            ),
          );
          return;
        }

        final data = driverDoc.data()!;
        final isVerified = data['isVerified'] ?? false;
        final submitted = data['documentsSubmitted'] ?? false;

        if (isVerified) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
          );
        } else if (submitted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const PendingApprovalScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const DocumentVerificationScreen(),
            ),
          );
        }
      } else if (role == 'passenger') {
        // Go to user home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        // Unknown role → role selector
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
        );
      }
    } catch (e) {
      print('Auth check error: $e');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const GetStartedScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _backgroundController.dispose();
    _textController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background gradient
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      Colors.black,
                      const Color(0xFF6C0A5A),
                      _backgroundAnimation.value,
                    )!,
                    Color.lerp(
                      Colors.black,
                      const Color(0xFF6C0A5A),
                      _backgroundAnimation.value,
                    )!,
                  ],
                ),
              ),
            ),
          ),

          // Particles
          AnimatedBuilder(
            animation: _particlesController,
            builder: (_, __) => CustomPaint(
              painter: ParticlePainter(
                particles: _particles,
                animation: _particlesController.value,
              ),
              size: MediaQuery.of(context).size,
            ),
          ),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, __) => Transform.scale(
                    scale: _logoScaleAnimation.value,
                    child: Transform.rotate(
                      angle: _logoRotationAnimation.value,
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 300,
                        height: 300,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 300,
                          height: 300,
                          decoration: const BoxDecoration(
                            color: Color(0xFF6C0A5A),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.directions_car,
                            color: Colors.white,
                            size: 120,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SlideTransition(
                  position: _textSlideAnimation,
                  child: FadeTransition(
                    opacity: _textOpacityAnimation,
                    child: const Column(
                      children: [
                        Text(
                          "Your ride your Comfort",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 40),
                        Text(
                          "Created By Uswah Abid",
                          style: TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
