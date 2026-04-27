import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RideService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static String? get _uid => _auth.currentUser?.uid;

  // ─────────────────────────────────────
  // PASSENGER — Book a ride
  // ─────────────────────────────────────
  static Future<String?> bookRide({
    required String passengerId,
    required String passengerName,
    required String pickup,
    required String destination,
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    required double fare,
    required double distance,
    required int estimatedTime,
    required String rideType,
    required String paymentMethod,
  }) async {
    try {
      final docRef = await _db.collection('rides').add({
        'passengerId': passengerId,
        'passengerName': passengerName,
        'driverId': null,
        'driverName': null,
        'pickupAddress': pickup,
        'dropAddress': destination,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'dropLat': dropLat,
        'dropLng': dropLng,
        'fare': fare,
        'distance': distance,
        'estimatedTime': estimatedTime,
        'rideType': rideType,
        'paymentMethod': paymentMethod,
        'status': 'searching',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Ride created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Book ride error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────
  // DRIVER — Listen for nearby rides
  // ─────────────────────────────────────
  static Stream<QuerySnapshot> listenForNearbyRides() {
    return _db
        .collection('rides')
        .where('status', isEqualTo: 'searching')
        .snapshots();
  }

  // ─────────────────────────────────────
  // DRIVER — Accept a ride
  // ─────────────────────────────────────
  static Future<bool> acceptRide(String rideId) async {
    final uid = _uid;
    if (uid == null) return false;

    try {
      final driverDoc = await _db.collection('drivers').doc(uid).get();
      final driverData = driverDoc.data() ?? {};

      await _db.collection('rides').doc(rideId).update({
        'status': 'accepted',
        'driverId': uid,
        'driverName':
            driverData['fullName'] ??
            '${driverData['firstName'] ?? ''} ${driverData['lastName'] ?? ''}'
                .trim(),
        'driverRating': driverData['rating'] ?? 0.0,
        'driverPhone': driverData['phone'] ?? '',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      await _db.collection('drivers').doc(uid).update({
        'currentRideId': rideId,
        'isBusy': true,
      });

      return true;
    } catch (e) {
      print('Accept ride error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────
  // DRIVER — Decline a ride
  // ─────────────────────────────────────
  static Future<void> declineRide(String rideId) async {
    try {
      await _db.collection('rides').doc(rideId).update({
        'status': 'searching',
        'driverId': null,
      });
    } catch (e) {
      print('Decline ride error: $e');
    }
  }

  // ─────────────────────────────────────
  // DRIVER — Start ride
  // ─────────────────────────────────────
  static Future<void> startRide(String rideId) async {
    await _db.collection('rides').doc(rideId).update({
      'status': 'ongoing',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─────────────────────────────────────
  // DRIVER — Complete ride
  // ─────────────────────────────────────
  static Future<void> completeRide(String rideId, double fare) async {
    final uid = _uid;
    if (uid == null) return;

    try {
      await _db.collection('rides').doc(rideId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
        'finalFare': fare,
      });

      final driverDoc = await _db.collection('drivers').doc(uid).get();
      final currentTrips = (driverDoc.data()?['totalTrips'] ?? 0) as int;
      final currentEarnings =
          (driverDoc.data()?['todayEarnings'] ?? 0.0) as double;

      await _db.collection('drivers').doc(uid).update({
        'currentRideId': null,
        'isBusy': false,
        'totalTrips': currentTrips + 1,
        'todayEarnings': currentEarnings + fare,
      });
    } catch (e) {
      print('Complete ride error: $e');
    }
  }

  // ─────────────────────────────────────
  // PASSENGER — Stream ride status
  // ─────────────────────────────────────
  static Stream<DocumentSnapshot> streamRideStatus(String rideId) {
    return _db.collection('rides').doc(rideId).snapshots();
  }

  // ─────────────────────────────────────
  // PASSENGER — Cancel ride
  // ─────────────────────────────────────
  static Future<void> cancelRide(String rideId) async {
    await _db.collection('rides').doc(rideId).update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }

  // ─────────────────────────────────────
  // Stream single ride
  // ─────────────────────────────────────
  static Stream<DocumentSnapshot> streamRide(String rideId) {
    return _db.collection('rides').doc(rideId).snapshots();
  }
}
