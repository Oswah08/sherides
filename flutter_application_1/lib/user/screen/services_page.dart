import 'package:flutter/material.dart';
import 'history_page.dart';
import 'search.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFF6C095A),
        title: const Text(
          "Services",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.directions_car,
                    color: Color(0xFF6C095A),
                    size: 40,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Choose Service",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C095A),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Select any service to continue",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6C095A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Buttons Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  // Book Ride Button
                  _buildServiceButton(
                    icon: Icons.directions_car,
                    title: "Book Ride",
                    color: Color(0xFF6C095A),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SearchLocationPage(),
                        ),
                      );
                    },
                  ),

                  // Share Live Button
                  _buildServiceButton(
                    icon: Icons.share_location,
                    title: "Share Live",
                    color: Colors.blue,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Share Live - Coming Soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),

                  // Premium Button
                  _buildServiceButton(
                    icon: Icons.directions_car_filled,
                    title: "Premium",
                    color: Colors.orange,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Premium - Coming Soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),

                  // Group Ride Button
                  _buildServiceButton(
                    icon: Icons.groups,
                    title: "Group Ride",
                    color: Colors.brown,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Group Ride - Coming Soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),

                  // Safety Button
                  _buildServiceButton(
                    icon: Icons.shield,
                    title: "Safety",
                    color: Colors.red,
                    onTap: () {
                      _showSafetyDialog(context);
                    },
                  ),

                  // Schedule Button
                  // History Button
                  _buildServiceButton(
                    icon: Icons.history,
                    title: "History",
                    color: Colors.pink,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              HistoryPage(), // Your history page class
                        ),
                      );
                    },
                  ),

                  // Explore Button
                  _buildServiceButton(
                    icon: Icons.explore,
                    title: "Explore",
                    color: Colors.green,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Explore - Coming Soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(15),
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        splashColor: color.withOpacity(0.3),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSafetyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Safety Features',
          style: TextStyle(color: Colors.red[700]),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _safetyItem('🚨 Emergency SOS', 'One-tap emergency button'),
            const SizedBox(height: 10),
            _safetyItem('👮 24/7 Support', 'Live customer support'),
            const SizedBox(height: 10),
            _safetyItem('📍 Live Tracking', 'Real-time location sharing'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSOSAlert(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('SOS Alert'),
          ),
        ],
      ),
    );
  }

  Widget _safetyItem(String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(title.split(' ')[0]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.substring(2),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSOSAlert(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 10),
            Text('SOS Alert Activated!', style: TextStyle(color: Colors.red)),
          ],
        ),
        content: const Text(
          'Emergency services have been notified. Help is on the way!',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('SOS Alert Cancelled'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
