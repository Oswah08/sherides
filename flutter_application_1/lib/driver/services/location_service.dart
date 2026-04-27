import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static Stream<Position>? _positionStream;

  // ─────────────────────────────────────
  // Start streaming location to Firestore
  // ─────────────────────────────────────
  static Future<Stream<LatLng>?> startTracking() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    // Check permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return null;

    // Settings for location stream
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // update every 10 meters
    );

    // Convert position stream to LatLng stream
    final stream =
        Geolocator.getPositionStream(
          locationSettings: locationSettings,
        ).asyncMap((position) async {
          // Push to Firestore every update
          await _db.collection('drivers').doc(uid).update({
            'latitude': position.latitude,
            'longitude': position.longitude,
            'lastSeen': FieldValue.serverTimestamp(),
            'heading': position.heading,
            'speed': position.speed,
          });
          return LatLng(position.latitude, position.longitude);
        });

    return stream;
  }

  // ─────────────────────────────────────
  // Get current position once
  // ─────────────────────────────────────
  static Future<LatLng?> getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return null;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print('Location error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────
  // Stop tracking
  // ─────────────────────────────────────
  static Future<void> stopTracking() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('drivers').doc(uid).update({
      'isOnline': false,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  // ─────────────────────────────────────
  // Watch another driver's location
  // (used by passenger side later)
  // ─────────────────────────────────────
  static Stream<LatLng> watchDriverLocation(String driverId) {
    return _db.collection('drivers').doc(driverId).snapshots().map((doc) {
      final data = doc.data();
      return LatLng(
        (data?['latitude'] ?? 24.8607).toDouble(),
        (data?['longitude'] ?? 67.0011).toDouble(),
      );
    });
  }
}
