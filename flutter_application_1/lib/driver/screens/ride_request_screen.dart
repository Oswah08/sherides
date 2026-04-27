import 'package:flutter/material.dart';
import 'trip_detail_screen.dart';

class RideRequestScreen extends StatelessWidget {
  const RideRequestScreen({super.key});

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Fake map background ──
          Positioned.fill(
            child: Image.asset(
              'assets/images/map_placeholder.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFEAE6F0),
                child: CustomPaint(painter: _FakeMapPainter()),
              ),
            ),
          ),

          // ── No Thanks button top left ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Text(
                    'X  No Thanks',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Route line drawn on map (fake) ──
          Positioned.fill(child: CustomPaint(painter: _RoutePainter())),

          // ── Bottom request card ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Trip time badge ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '25 min',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _purple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Trip info row ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _InfoChip(label: '\$12.50'),
                      _InfoChip(label: '4.5 km'),
                      _InfoChip(label: 'x 3.5'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Pickup location ──
                  _LocationRow(
                    icon: Icons.radio_button_checked,
                    iconColor: _purple,
                    text: '1 Ash Park, Pembroke Dock, SA72',
                  ),
                  const SizedBox(height: 10),

                  // ── Drop location ──
                  _LocationRow(
                    icon: Icons.location_on,
                    iconColor: Colors.red,
                    text: '54 Hollybank Rd, Southampton',
                  ),
                  const SizedBox(height: 24),

                  // ── TAP TO ACCEPT button ──
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _onAccept(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'TAP TO ACCEPT  15',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onAccept(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const TripDetailScreen()),
    );
  }
}

// ── Small info chip ──
class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF5E6F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF6B0F6E),
        ),
      ),
    );
  }
}

// ── Location row ──
class _LocationRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _LocationRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Fake map painter ──
class _FakeMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEAE6F0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    for (double y = 80; y < size.height; y += 90) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), road);
    }
    for (double x = 60; x < size.width; x += 90) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), road);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Fake route painter ──
class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6B0F6E)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.3, size.height * 0.7)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.5,
        size.width * 0.6,
        size.height * 0.5,
        size.width * 0.65,
        size.height * 0.3,
      );
    canvas.drawPath(path, paint);

    // Start dot
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.7),
      8,
      Paint()..color = const Color(0xFF6B0F6E),
    );
    // End dot
    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.3),
      8,
      Paint()..color = Colors.red,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
