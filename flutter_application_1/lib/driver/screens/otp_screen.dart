import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'congratulations_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  bool _isChecking = false;
  bool _isResending = false;
  Timer? _autoCheckTimer;
  int _secondsLeft = 60;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startAutoCheck();
    _startCountdown();
  }

  @override
  void dispose() {
    _autoCheckTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ── Auto-check every 3 seconds if email was verified ──
  void _startAutoCheck() {
    _autoCheckTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final verified = await AuthService.checkEmailVerified();
      if (verified && mounted) {
        _autoCheckTimer?.cancel();
        await AuthService.updateEmailVerified();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CongratulationsScreen(type: CongratsType.verified),
          ),
        );
      }
    });
  }

  // ── Countdown for resend button ──
  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _countdownTimer?.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Back arrow ──
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back, color: _purple, size: 26),
                ),
              ),

              const Spacer(flex: 2),

              // ── Email icon ──
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: _lightPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_unread_outlined,
                  color: _purple,
                  size: 50,
                ),
              ),
              const SizedBox(height: 28),

              // ── Title ──
              const Text(
                'Verify Your Email',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 12),

              // ── Subtitle ──
              Text(
                'We sent a verification link to\n${AuthService.currentUser?.email ?? "your email"}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // ── Auto checking indicator ──
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _purple,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Waiting for verification...',
                      style: TextStyle(
                        fontSize: 13,
                        color: _purple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Steps ──
              _StepTile(number: '1', text: 'Open the email we sent you'),
              const SizedBox(height: 12),
              _StepTile(number: '2', text: 'Click the verification link'),
              const SizedBox(height: 12),
              _StepTile(number: '3', text: 'Come back here — it auto-detects!'),

              const Spacer(flex: 2),

              // ── Manual check button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isChecking ? null : _manualCheck,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    disabledBackgroundColor: _purple.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: _isChecking
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "I've verified my email",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Resend button ──
              GestureDetector(
                onTap: (_secondsLeft == 0 && !_isResending)
                    ? _resendEmail
                    : null,
                child: Text(
                  _secondsLeft > 0
                      ? 'Resend email in ${_secondsLeft}s'
                      : _isResending
                      ? 'Sending...'
                      : 'Resend verification email',
                  style: TextStyle(
                    fontSize: 13,
                    color: _secondsLeft == 0 ? _purple : Colors.black38,
                    fontWeight: _secondsLeft == 0
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ── Bottom pill ──
              Container(
                width: 80,
                height: 4,
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _manualCheck() async {
    setState(() => _isChecking = true);
    final verified = await AuthService.checkEmailVerified();
    if (verified && mounted) {
      await AuthService.updateEmailVerified();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const CongratulationsScreen(type: CongratsType.verified),
        ),
      );
    } else {
      setState(() => _isChecking = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Email not verified yet. Please click the link in your email.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _resendEmail() async {
    setState(() => _isResending = true);
    await AuthService.resendVerificationEmail();
    setState(() {
      _isResending = false;
      _secondsLeft = 60;
    });
    _startCountdown();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email resent!')),
      );
    }
  }
}

// ── Step instruction tile ──
class _StepTile extends StatelessWidget {
  final String number;
  final String text;

  const _StepTile({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: Color(0xFF6B0F6E),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87)),
      ],
    );
  }
}
