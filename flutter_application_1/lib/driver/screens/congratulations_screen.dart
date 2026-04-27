import 'package:flutter/material.dart';
import 'location_permission_screen.dart';
import 'role_selector_screen.dart';

enum CongratsType { verified, passwordReset }

class CongratulationsScreen extends StatelessWidget {
  final CongratsType type;
  const CongratulationsScreen({super.key, required this.type});

  static const _purple = Color(0xFF6B0F6E);

  @override
  Widget build(BuildContext context) {
    final isVerified = type == CongratsType.verified;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 3),

              // ── Big purple checkmark ──
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _purple, width: 3),
                ),
                child: const Icon(Icons.check, color: _purple, size: 60),
              ),
              const SizedBox(height: 36),

              // ── Title ──
              const Text(
                'Congratulation!!!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 14),

              // ── Subtitle ──
              Text(
                isVerified
                    ? 'You have been Successfully Verified'
                    : 'You have successfully Reset Your Password',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black45),
              ),

              const Spacer(flex: 3),

              // ── Continue button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (isVerified) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RoleSelectorScreen(),
                        ),
                        (route) => false,
                      );
                    } else {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isVerified ? 'Get Started' : 'Back to Login',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Bottom pill ──
              Center(
                child: Container(
                  width: 80,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _purple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
