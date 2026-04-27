import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'driver_home_screen.dart';
import '../services/auth_service.dart';
import 'get_started_screen.dart';

class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  @override
  void initState() {
    super.initState();
    _listenForApproval();
  }

  // ── Auto-detect when admin approves ──
  void _listenForApproval() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    FirebaseFirestore.instance
        .collection('drivers')
        .doc(uid)
        .snapshots()
        .listen((doc) {
          if (!mounted) return;
          final data = doc.data();
          if (data == null) return;

          final isVerified = data['isVerified'] ?? false;
          final status = data['verificationStatus'] ?? 'pending';

          if (isVerified && status == 'approved') {
            // Admin approved → go to home
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
              (route) => false,
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // ── Icon ──
              Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: _lightPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: _purple,
                  size: 55,
                ),
              ),
              const SizedBox(height: 32),

              // ── Title ──
              const Text(
                'Verification Pending',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 14),

              // ── Subtitle ──
              const Text(
                'Your documents have been submitted successfully. Our team will review them to confirm you are a female driver.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),

              // ── Status steps ──
              _StatusStep(
                icon: Icons.upload_file,
                title: 'Documents Submitted',
                subtitle: 'We received your documents',
                isDone: true,
              ),
              const SizedBox(height: 16),
              _StatusStep(
                icon: Icons.manage_search,
                title: 'Under Review',
                subtitle: 'Admin is checking your documents',
                isDone: false,
                isActive: true,
              ),
              const SizedBox(height: 16),
              _StatusStep(
                icon: Icons.verified_user,
                title: 'Verified & Approved',
                subtitle: "You'll be notified when approved",
                isDone: false,
              ),

              const Spacer(flex: 2),

              // ── Waiting indicator ──
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                      'Waiting for admin approval...',
                      style: TextStyle(
                        fontSize: 13,
                        color: _purple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Logout ──
              GestureDetector(
                onTap: () async {
                  await AuthService.signOut();
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GetStartedScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black38,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isActive;

  static const _purple = Color(0xFF6B0F6E);

  const _StatusStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDone,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDone
                ? Colors.green
                : isActive
                ? _purple
                : Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isDone ? Icons.check : icon,
            color: isDone || isActive ? Colors.white : Colors.grey,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDone || isActive ? Colors.black87 : Colors.black38,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
        ),
      ],
    );
  }
}
