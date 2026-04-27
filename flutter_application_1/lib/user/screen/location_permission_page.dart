import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';
import 'location_circle_map.dart';

class LocationPermissionPage extends StatefulWidget {
  final bool canSkip; // Whether skip button should show

  const LocationPermissionPage({super.key, this.canSkip = true});

  @override
  State<LocationPermissionPage> createState() => _LocationPermissionPageState();
}

class _LocationPermissionPageState extends State<LocationPermissionPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () => _showCustomLocationDialog());
  }

  // Show in-app location dialog
  void _showCustomLocationDialog() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousSkip = prefs.getBool('locationAllowed');
    int permissionCount = prefs.getInt('permissionCount') ?? 0;

    // If previously allowed, check if this is second time
    if (previousSkip == true) {
      if (permissionCount >= 1) {
        // Second time or more - go to LocationCircleMap
        _goToLocationCircleMap();
      } else {
        // First time - go to home
        _goToHomePage();
      }
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Enable Location",
            style: TextStyle(
              color: Color(0xFF6C0A5A),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "SheRide needs your location to show rides near you. "
            "Do you want to allow location access?",
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            if (widget.canSkip) // Show skip only if allowed
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _skipPermission();
                },
                child: const Text("Skip", style: TextStyle(color: Colors.grey)),
              ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _requestLocationPermission();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C0A5A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Allow"),
            ),
          ],
        );
      },
    );
  }

  // Request permission from OS
  Future<void> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showGPSOffDialog();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    final prefs = await SharedPreferences.getInstance();
    int permissionCount = prefs.getInt('permissionCount') ?? 0;

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      await prefs.setBool('locationAllowed', true);
      permissionCount++;
      await prefs.setInt('permissionCount', permissionCount);

      // Navigate based on permission count
      if (permissionCount >= 2) {
        _goToLocationCircleMap();
      } else {
        _goToHomePage();
      }
    } else {
      await prefs.setBool('locationAllowed', false);
      _goToHomePage();
    }
  }

  // Skip handler
  Future<void> _skipPermission() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('locationAllowed', false);
    _goToHomePage();
  }

  void _goToHomePage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _goToLocationCircleMap() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LocationCircleMap()),
    );
  }

  void _showGPSOffDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "GPS is off",
          style: TextStyle(
            color: Color(0xFF6C0A5A),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          "Please turn on GPS to use location features.",
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Color(0xFF6C0A5A))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Location Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF6C0A5A).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Color(0xFF6C0A5A),
                  size: 60,
                ),
              ),

              const SizedBox(height: 30),

              // Title
              const Text(
                "Location Access",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C0A5A),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              // Description
              const Text(
                "We need your location to find rides near you and ensure your safety during trips.",
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Loading Indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C0A5A)),
              ),

              const SizedBox(height: 20),

              const Text(
                "Checking location permission...",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
