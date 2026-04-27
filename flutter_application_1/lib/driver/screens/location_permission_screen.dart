import 'package:flutter/material.dart';
import 'document_verification_screen.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _purple,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Purple background fills screen ──
            Container(color: _purple),

            // ── Bottom sheet style white card with popup ──
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _lightPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Location icon row ──
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: _purple,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Enable Location',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _purple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Description ──
                      const Text(
                        '"SheRide needs your location to show rides near you.\n"Do you want to allow location access?"',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Skip / Allow buttons ──
                      Row(
                        children: [
                          // Skip
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _onSkip(context),
                              child: Container(
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: const Text(
                                  'Skip',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Allow
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _onAllow(context),
                              child: Container(
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _purple,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: const Text(
                                  'Allow',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAllow(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DocumentVerificationScreen()),
    );
  }

  void _onSkip(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DocumentVerificationScreen()),
    );
  }
}
