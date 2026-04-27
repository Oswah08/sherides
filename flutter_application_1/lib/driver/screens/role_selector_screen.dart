import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'driver_home_screen.dart';
import 'document_verification_screen.dart';
import 'pending_approval_screen.dart';
import 'get_started_screen.dart';
import '../../user/screen/trusted_contacts.dart';

class RoleSelectorScreen extends StatefulWidget {
  const RoleSelectorScreen({super.key});

  @override
  State<RoleSelectorScreen> createState() => _RoleSelectorScreenState();
}

class _RoleSelectorScreenState extends State<RoleSelectorScreen> {
  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);
  static const _blue = Color(0xFF0D8ABC);

  bool _isDriverLoading = false;
  bool _isPassengerLoading = false;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? '';
    final nameParts = displayName.split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts[0] : 'User';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 1),

              // ── Top logout ──
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _onLogout,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.logout, color: _purple, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 13,
                            color: _purple,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // ── Logo ──
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  color: _lightPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_car,
                  color: _purple,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),

              // ── Title ──
              const Text(
                'SheRides',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 6),

              // ── Welcome message ──
              Text(
                displayName.isNotEmpty
                    ? 'Welcome back, $firstName! 👋'
                    : 'How are you using SheRides today?',
                style: const TextStyle(fontSize: 14, color: Colors.black45),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),

              // ── Question ──
              const Text(
                'Choose your role',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'You can switch roles anytime',
                style: TextStyle(fontSize: 12, color: Colors.black38),
              ),
              const SizedBox(height: 24),

              // ── Driver card ──
              _RoleCard(
                icon: Icons.drive_eta,
                title: 'I am a Driver',
                subtitle: 'Accept rides, go online and earn money',
                color: _purple,
                isLoading: _isDriverLoading,
                onTap: (_isDriverLoading || _isPassengerLoading)
                    ? null
                    : () => _selectDriver(),
                features: const [
                  '📍 Real-time GPS tracking',
                  '💰 Earn per trip',
                  '⭐ Build your rating',
                ],
              ),
              const SizedBox(height: 16),

              // ── Passenger card ──
              _RoleCard(
                icon: Icons.person,
                title: 'I am a Passenger',
                subtitle: 'Book a safe ride with a verified female driver',
                color: _blue,
                isLoading: _isPassengerLoading,
                onTap: (_isDriverLoading || _isPassengerLoading)
                    ? null
                    : () => _selectPassenger(
                        firstName: firstName,
                        lastName: lastName,
                      ),
                features: const [
                  '🚗 Female drivers only',
                  '🔒 Safe & verified',
                  '📱 Live tracking',
                ],
              ),

              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────
  // Select Driver
  // ─────────────────────────────────────
  Future<void> _selectDriver() async {
    setState(() => _isDriverLoading = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _isDriverLoading = false);
      return;
    }

    try {
      // Save role to Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'role': 'driver',
      }, SetOptions(merge: true));

      // Check driver verification status
      final driverDoc = await FirebaseFirestore.instance
          .collection('drivers')
          .doc(uid)
          .get();

      if (!mounted) return;

      if (!driverDoc.exists) {
        // First time driver — go to document verification
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DocumentVerificationScreen()),
          (route) => false,
        );
        return;
      }

      final data = driverDoc.data()!;
      final bool isVerified = data['isVerified'] ?? false;
      final bool documentsSubmitted = data['documentsSubmitted'] ?? false;

      if (isVerified) {
        // ✅ Verified driver → go to home
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
          (route) => false,
        );
      } else if (documentsSubmitted) {
        // ⏳ Waiting for approval
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const PendingApprovalScreen()),
          (route) => false,
        );
      } else {
        // 📄 Needs to upload documents
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DocumentVerificationScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      print('Driver select error: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isDriverLoading = false);
    }
  }

  // ─────────────────────────────────────
  // Select Passenger
  // ─────────────────────────────────────
  Future<void> _selectPassenger({
    required String firstName,
    required String lastName,
  }) async {
    setState(() => _isPassengerLoading = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _isPassengerLoading = false);
      return;
    }

    try {
      // Save role to Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'role': 'passenger',
      }, SetOptions(merge: true));

      // Check if trusted contacts already set up
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!mounted) return;

      final data = userDoc.data() ?? {};
      final List trustedContacts = data['trustedContacts'] ?? [];
      final bool setupComplete = data['passengerSetupComplete'] ?? false;

      if (setupComplete || trustedContacts.isNotEmpty) {
        // Already set up → go to user home
        // TODO: Replace with UserHomeScreen() when available
        _showComingSoon();
      } else {
        // First time → set up trusted contacts
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => TrustedContactsScreen(
              role: 'passenger',
              firstName: firstName,
              lastName: lastName,
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      print('Passenger select error: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isPassengerLoading = false);
    }
  }

  // ─────────────────────────────────────
  // Logout
  // ─────────────────────────────────────
  Future<void> _onLogout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const GetStartedScreen()),
        (route) => false,
      );
    }
  }

  // ─────────────────────────────────────
  // Coming soon placeholder
  // ─────────────────────────────────────
  void _showComingSoon() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.rocket_launch, color: Color(0xFF6B0F6E)),
            SizedBox(width: 10),
            Text('Almost Ready!', style: TextStyle(color: Color(0xFF6B0F6E))),
          ],
        ),
        content: const Text(
          'The passenger module is being integrated. Check back soon!',
          style: TextStyle(color: Colors.black54),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B0F6E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────
// Role Card Widget
// ─────────────────────────────────────
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isLoading;
  final VoidCallback? onTap;
  final List<String> features;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isLoading,
    required this.onTap,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(isLoading ? 0.6 : 0.25),
            width: isLoading ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row ──
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: isLoading
                      ? Padding(
                          padding: const EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: color,
                          ),
                        )
                      : Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: color.withOpacity(0.5),
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Divider ──
            Divider(color: color.withOpacity(0.15), height: 1),
            const SizedBox(height: 12),

            // ── Features ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: features
                  .map(
                    (f) => Flexible(
                      child: Text(
                        f,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
