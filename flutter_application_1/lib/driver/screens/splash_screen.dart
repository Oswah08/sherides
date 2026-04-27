import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'get_started_screen.dart';
import 'role_selector_screen.dart';
import 'driver_home_screen.dart';
import 'document_verification_screen.dart';
import 'pending_approval_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _purple = Color(0xFF6B0F6E);

  // ── Animation controllers ──
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _carController;
  late AnimationController _lineController;
  late AnimationController _createdByController;

  // ── Animations ──
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<Offset> _logoSlide;
  late Animation<double> _carSlide;
  late Animation<double> _lineGrow;
  late Animation<double> _textFade;
  late Animation<double> _taglineFade;
  late Animation<double> _createdByFade;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
    _navigateAfterDelay();
  }

  void _setupAnimations() {
    // Logo fade + scale
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoFade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.elasticOut),
    );

    // Logo slide up
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    // Line grow animation
    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _lineGrow = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _lineController, curve: Curves.easeInOut),
    );

    // Car slide animation
    _carController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _carSlide = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _carController, curve: Curves.easeInOut));

    // Text fade
    _textFade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    // Tagline fade (delayed)
    _taglineFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    // Created by fade
    _createdByController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _createdByFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _createdByController, curve: Curves.easeIn),
    );
  }

  void _startAnimations() async {
    // Step 1: line grows from top
    await Future.delayed(const Duration(milliseconds: 200));
    _lineController.forward();

    // Step 2: car slides along line
    await Future.delayed(const Duration(milliseconds: 400));
    _carController.forward();

    // Step 3: logo + text fades in
    await Future.delayed(const Duration(milliseconds: 600));
    _fadeController.forward();
    _slideController.forward();

    // Step 4: created by fades in at bottom
    await Future.delayed(const Duration(milliseconds: 1200));
    _createdByController.forward();
  }

  void _navigateAfterDelay() {
    Timer(const Duration(seconds: 4), () async {
      if (!mounted) return;

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        // Not logged in
        _goTo(const GetStartedScreen());
        return;
      }

      // Check role in Firestore
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (!userDoc.exists) {
          _goTo(const RoleSelectorScreen());
          return;
        }

        final role = userDoc.data()?['role'] ?? '';

        switch (role) {
          case 'driver':
            await _navigateDriver(user.uid);
            break;
          case 'passenger':
            // TODO: go to user home
            _goTo(const RoleSelectorScreen());
            break;
          default:
            _goTo(const RoleSelectorScreen());
        }
      } catch (e) {
        _goTo(const GetStartedScreen());
      }
    });
  }

  Future<void> _navigateDriver(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('drivers')
        .doc(uid)
        .get();

    if (!mounted) return;

    if (!doc.exists) {
      _goTo(const DocumentVerificationScreen());
      return;
    }

    final data = doc.data()!;
    final isVerified = data['isVerified'] ?? false;
    final submitted = data['documentsSubmitted'] ?? false;

    if (isVerified) {
      _goTo(const DriverHomeScreen());
    } else if (submitted) {
      _goTo(const PendingApprovalScreen());
    } else {
      _goTo(const DocumentVerificationScreen());
    }
  }

  void _goTo(Widget screen) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _carController.dispose();
    _lineController.dispose();
    _createdByController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _purple,
      body: Stack(
        children: [
          // ── Background gradient ──
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF8B0F8B),
                  _purple,
                  const Color(0xFF4A0A4A),
                ],
              ),
            ),
          ),

          // ── Main content (centered) ──
          Center(
            child: SlideTransition(
              position: _logoSlide,
              child: FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Logo row: pin + line + car + SheRides ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Left: pin + animated line + car (vertical)
                          SizedBox(
                            width: 60,
                            height: 120,
                            child: AnimatedBuilder(
                              animation: Listenable.merge([
                                _lineController,
                                _carController,
                              ]),
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: _LogoPainter(
                                    lineProgress: _lineGrow.value,
                                    carProgress: _carSlide.value,
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 4),

                          // Right: SheRides text
                          FadeTransition(
                            opacity: _textFade,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // SheRides text
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'S',
                                        style: TextStyle(
                                          fontSize: 52,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          height: 1,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'he',
                                        style: TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.w300,
                                          color: Colors.white70,
                                          height: 1,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Rides',
                                        style: TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          height: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Tagline
                                FadeTransition(
                                  opacity: _taglineFade,
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 4, top: 4),
                                    child: Text(
                                      'Just a Comfort',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white60,
                                        fontStyle: FontStyle.italic,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Created by at bottom ──
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _createdByFade,
              child: const Column(
                children: [
                  Text(
                    'Created by',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white38,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Uswah Abid',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white60,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Loading dots at bottom center ──
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _createdByFade,
              child: Center(child: _LoadingDots()),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Custom painter for logo (pin + line + car) ──
class _LogoPainter extends CustomPainter {
  final double lineProgress;
  final double carProgress;

  _LogoPainter({required this.lineProgress, required this.carProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // ── Draw pin at top ──
    final pinCenter = Offset(size.width * 0.35, 16);
    final pinPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Pin circle
    canvas.drawCircle(pinCenter, 10, pinPaint);
    // Pin inner circle (hollow)
    canvas.drawCircle(pinCenter, 5, Paint()..color = const Color(0xFF6B0F6E));

    // Pin tail
    final path = Path()
      ..moveTo(pinCenter.dx - 6, pinCenter.dy + 6)
      ..quadraticBezierTo(
        pinCenter.dx,
        pinCenter.dy + 24,
        pinCenter.dx,
        pinCenter.dy + 20,
      )
      ..quadraticBezierTo(
        pinCenter.dx,
        pinCenter.dy + 24,
        pinCenter.dx + 6,
        pinCenter.dy + 6,
      );
    canvas.drawPath(path, pinPaint);

    // ── Draw curved line from pin down ──
    final lineEndY = 26 + (size.height - 40) * lineProgress;
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final linePath = Path()
      ..moveTo(pinCenter.dx, pinCenter.dy + 20)
      ..cubicTo(
        pinCenter.dx - 20,
        pinCenter.dy + 40,
        pinCenter.dx + 20,
        lineEndY - 40,
        pinCenter.dx,
        lineEndY,
      );

    canvas.drawPath(linePath, linePaint);

    // ── Draw car at end of line ──
    if (carProgress > 0) {
      final carY = 26 + (size.height - 40) * carProgress;
      final carX = pinCenter.dx;

      _drawCar(canvas, Offset(carX - 18, carY - 8), 36, 16);
    }
  }

  void _drawCar(Canvas canvas, Offset topLeft, double w, double h) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Car body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(topLeft.dx, topLeft.dy + h * 0.3, w, h * 0.7),
      const Radius.circular(4),
    );
    canvas.drawRRect(bodyRect, paint);

    // Car roof
    final roofPath = Path()
      ..moveTo(topLeft.dx + w * 0.2, topLeft.dy + h * 0.3)
      ..lineTo(topLeft.dx + w * 0.3, topLeft.dy)
      ..lineTo(topLeft.dx + w * 0.75, topLeft.dy)
      ..lineTo(topLeft.dx + w * 0.85, topLeft.dy + h * 0.3)
      ..close();
    canvas.drawPath(roofPath, paint);

    // Wheels
    final wheelPaint = Paint()
      ..color = const Color(0xFF6B0F6E)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(topLeft.dx + w * 0.25, topLeft.dy + h),
      h * 0.28,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(topLeft.dx + w * 0.25, topLeft.dy + h),
      h * 0.16,
      wheelPaint,
    );
    canvas.drawCircle(
      Offset(topLeft.dx + w * 0.75, topLeft.dy + h),
      h * 0.28,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(topLeft.dx + w * 0.75, topLeft.dy + h),
      h * 0.16,
      wheelPaint,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.lineProgress != lineProgress || old.carProgress != carProgress;
}

// ── Animated loading dots ──
class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i / 3;
            final value = ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity = value < 0.5 ? value * 2 : (1 - value) * 2;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(opacity.clamp(0.2, 1.0)),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
