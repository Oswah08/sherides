import 'package:flutter/material.dart';

class RatingsScreen extends StatelessWidget {
  const RatingsScreen({super.key});

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  final List<Map<String, dynamic>> _reviews = const [
    {
      'date': 'FEB\'19',
      'stars': 4,
      'comment':
          'Your service is very good, the experience that I had was incredible.',
    },
    {
      'date': 'FEB\'19',
      'stars': 4,
      'comment':
          'Your service is very good, the experience that I had was incredible.',
    },
    {'date': 'FEB\'19', 'stars': 5, 'comment': ''},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Ratings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Rating summary ──
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  // Big score
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '4.5',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < 4 ? Icons.star : Icons.star_half,
                            color: _purple,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '1415 users',
                        style: TextStyle(fontSize: 12, color: Colors.black45),
                      ),
                    ],
                  ),
                  const SizedBox(width: 32),

                  // Circular progress
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 90,
                        height: 90,
                        child: CircularProgressIndicator(
                          value: 0.75,
                          strokeWidth: 8,
                          backgroundColor: _lightPurple,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _purple,
                          ),
                        ),
                      ),
                      Column(
                        children: const [
                          Text(
                            '2547',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Total Trips',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Reviews list ──
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _reviews.length,
                separatorBuilder: (_, __) => const Divider(height: 24),
                itemBuilder: (context, i) {
                  final r = _reviews[i];
                  return _ReviewTile(
                    date: r['date'],
                    stars: r['stars'],
                    comment: r['comment'],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final String date;
  final int stars;
  final String comment;

  const _ReviewTile({
    required this.date,
    required this.stars,
    required this.comment,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          date,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black45,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(
            5,
            (i) => Icon(
              Icons.star,
              color: i < stars ? const Color(0xFF6B0F6E) : Colors.grey.shade300,
              size: 18,
            ),
          ),
        ),
        if (comment.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            comment,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ],
    );
  }
}
