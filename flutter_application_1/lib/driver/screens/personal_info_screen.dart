import 'package:flutter/material.dart';
import 'ratings_screen.dart';
import '../services/auth_service.dart'; // add at top
import 'get_started_screen.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── Purple header ──
          Container(
            color: _purple,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 16,
              right: 16,
              bottom: 24,
            ),
            child: Column(
              children: [
                // top row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Avatar + rating
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    const CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white, size: 48),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '4.23',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _purple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Name
                const Text(
                  'Aisha Ali',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    _HeaderStat(value: '3350', label: 'Total Trips'),
                    _HeaderStat(value: '2.5', label: 'Years'),
                  ],
                ),
              ],
            ),
          ),

          // ── Personal Info section ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PERSONAL INFO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black38,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _InfoTile(
                    icon: Icons.phone_outlined,
                    text: '+1 987 654 3210',
                  ),
                  _InfoTile(
                    icon: Icons.email_outlined,
                    text: 'james@gozeit.com',
                  ),
                  _InfoTile(
                    icon: Icons.language_outlined,
                    text: 'English and Spanish',
                  ),
                  _InfoTile(
                    icon: Icons.home_outlined,
                    text: 'RMG hi., PO 2467, New York',
                  ),
                  const Divider(height: 32),
                  GestureDetector(
                    onTap: () async {
                      await AuthService.signOut();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GetStartedScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    child: const _InfoTile(
                      icon: Icons.logout,
                      text: 'Logout',
                      isLink: true,
                    ),
                  ),
                  const _InfoTile(icon: Icons.help_outline, text: 'Contact Us'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeaderStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isLink;

  const _InfoTile({
    required this.icon,
    required this.text,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6B0F6E), size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: isLink ? const Color(0xFF6B0F6E) : Colors.black87,
                fontWeight: isLink ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          if (isLink)
            const Icon(Icons.chevron_right, color: Color(0xFF6B0F6E), size: 20),
        ],
      ),
    );
  }
}
