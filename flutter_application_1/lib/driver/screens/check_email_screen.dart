import 'package:flutter/material.dart';
import 'congratulations_screen.dart';

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key});

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── Back arrow ──
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back, color: _purple, size: 26),
              ),

              const Spacer(flex: 2),

              // ── Title ──
              const Center(
                child: Text(
                  'Check your Email',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _purple,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Subtitle ──
              const Center(
                child: Text(
                  'We have send a reset password link to your email',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.black45),
                ),
              ),
              const SizedBox(height: 40),

              // ── Email envelope illustration ──
              Center(
                child: Image.asset(
                  'assets/images/check_email_illustration.png',
                  height: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: _lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.mark_email_unread_outlined,
                      size: 70,
                      color: _purple,
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // ── Open Email button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => _onOpenEmail(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Open Email',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Remember your password? Login ──
              Center(
                child: RichText(
                  text: TextSpan(
                    text: 'Remember your Password? ',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                    children: [
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: () =>
                              Navigator.popUntil(context, (r) => r.isFirst),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 13,
                              color: _purple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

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

  void _onOpenEmail(BuildContext context) {
    // Simulate email opened → password reset done
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const CongratulationsScreen(type: CongratsType.passwordReset),
      ),
    );
  }
}
