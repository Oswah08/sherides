import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class DocumentService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static final _picker = ImagePicker();

  // ─────────────────────────────────────
  // Pick image from gallery or camera
  // ─────────────────────────────────────
  static Future<File?> pickImage({bool fromCamera = false}) async {
    final XFile? picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 60, // compress to reduce size
      maxWidth: 800,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  // ─────────────────────────────────────
  // Convert image to Base64 string
  // ─────────────────────────────────────
  static Future<String?> imageToBase64(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print('Base64 error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────
  // Upload document to Firestore
  // ─────────────────────────────────────
  static Future<bool> uploadDocument({
    required String documentType, // 'birthCertificate', 'licence', etc
    required File imageFile,
    required Function(String error) onError,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        onError('Not logged in');
        return false;
      }

      // Add before the base64 conversion:
      // Ensure driver document exists first
      await _db.collection('drivers').doc(uid).set({
        'uid': uid,
        'isVerified': false,
        'documentsSubmitted': false,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Convert to base64
      final base64String = await imageToBase64(imageFile);
      if (base64String == null) {
        onError('Failed to process image');
        return false;
      }

      // Save to Firestore under documents subcollection
      await _db
          .collection('drivers')
          .doc(uid)
          .collection('documents')
          .doc(documentType)
          .set({
            'type': documentType,
            'imageBase64': base64String,
            'uploadedAt': FieldValue.serverTimestamp(),
            'status': 'pending', // pending → approved/rejected by admin
          });

      // Update driver's document status
      await _db.collection('drivers').doc(uid).set({
        'documents.$documentType': 'pending',
        'documentsSubmitted': false,
        'uid': uid,
        'isVerified': false,
        'verificationStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('✅ Document uploaded: $documentType');
      return true;
    } catch (e) {
      print('Upload error: $e');
      onError('Upload failed. Please try again.');
      return false;
    }
  }

  // ─────────────────────────────────────
  // Check how many docs uploaded
  // ─────────────────────────────────────
  static Future<Map<String, String>> getDocumentStatuses() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return {};

    final snapshot = await _db
        .collection('drivers')
        .doc(uid)
        .collection('documents')
        .get();

    final Map<String, String> statuses = {};
    for (final doc in snapshot.docs) {
      statuses[doc.id] = doc.data()['status'] ?? 'pending';
    }
    return statuses;
  }
}
