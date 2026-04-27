import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Get ride history for a user ──
  Future<List<dynamic>> getHistory(String uid) async {
    try {
      final snapshot = await _db
          .collection('ride_history')
          .where('uid', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Get history error: $e');
      return [];
    }
  }

  // Add this method to HistoryService class:
  Future<List<dynamic>> getUpcomingRides(String uid) async {
    return getUpcoming(uid);
  }

  // ── Get upcoming rides ──
  Future<List<dynamic>> getUpcoming(String uid) async {
    try {
      final snapshot = await _db
          .collection('ride_history')
          .where('uid', isEqualTo: uid)
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Get upcoming error: $e');
      return [];
    }
  }

  // ── Cancel a ride ──
  Future<bool> cancelRide(String rideId) async {
    try {
      await _db.collection('ride_history').doc(rideId).update({
        'status': 'cancelled',
      });
      return true;
    } catch (e) {
      print('Cancel ride error: $e');
      return false;
    }
  }
}
