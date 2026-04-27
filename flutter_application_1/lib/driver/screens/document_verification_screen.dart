import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../services/document_service.dart';
import 'pending_approval_screen.dart';

class DocumentVerificationScreen extends StatefulWidget {
  const DocumentVerificationScreen({super.key});

  @override
  State<DocumentVerificationScreen> createState() =>
      _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState
    extends State<DocumentVerificationScreen> {
  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  // Track selected gender
  String? _selectedGender;

  // Track upload state and files for each doc
  final Map<String, File?> _selectedFiles = {
    'birthCertificate': null,
    'vehicleRegistration': null,
    'drivingLicence': null,
    'cnic': null, // CNIC for gender verification
  };

  final Map<String, bool> _uploaded = {
    'birthCertificate': false,
    'vehicleRegistration': false,
    'drivingLicence': false,
    'cnic': false,
  };

  final Map<String, bool> _uploading = {
    'birthCertificate': false,
    'vehicleRegistration': false,
    'drivingLicence': false,
    'cnic': false,
  };

  final Map<String, String> _labels = {
    'birthCertificate': 'Birth Certificate',
    'vehicleRegistration': 'Vehicle Registration',
    'drivingLicence': 'Driving Licence',
    'cnic': 'CNIC / National ID (Gender Verification)',
  };

  final Map<String, String> _subtitles = {
    'birthCertificate': 'Upload a clear photo of your birth certificate',
    'vehicleRegistration': 'Upload your vehicle registration document',
    'drivingLicence': 'Upload your valid driving licence',
    'cnic':
        'Upload CNIC showing your gender — required to verify you are female',
  };

  bool _isSubmitting = false;

  bool get _allUploaded =>
      _uploaded.values.every((v) => v) && _selectedGender != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: _purple,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Document Verification',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            // ── Info banner ──
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _lightPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: _purple, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'SheRide is for female drivers only. Your CNIC will be reviewed to confirm gender.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _purple,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Gender selector ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Your Gender',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _GenderChip(
                        label: 'Female',
                        icon: Icons.female,
                        selected: _selectedGender == 'female',
                        onTap: () => setState(() => _selectedGender = 'female'),
                      ),
                      const SizedBox(width: 12),
                      _GenderChip(
                        label: 'Male',
                        icon: Icons.male,
                        selected: _selectedGender == 'male',
                        isDisabled: true,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'SheRide only accepts female drivers.',
                                style: TextStyle(color: Colors.white),
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  if (_selectedGender == 'female')
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Great! Please upload your documents below.',
                            style: TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Document list ──
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _labels.keys.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final key = _labels.keys.elementAt(index);
                  return _DocumentTile(
                    title: _labels[key]!,
                    subtitle: _subtitles[key]!,
                    isUploaded: _uploaded[key]!,
                    isUploading: _uploading[key]!,
                    selectedFile: _selectedFiles[key],
                    isCnic: key == 'cnic',
                    onPickImage: () => _pickAndUpload(key),
                  );
                },
              ),
            ),

            // ── Terms ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: RichText(
                text: const TextSpan(
                  text:
                      'By submitting, I confirm all documents are genuine and I am female.',
                  style: TextStyle(fontSize: 11, color: Colors.black38),
                ),
              ),
            ),

            // ── Submit button ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: (_allUploaded && !_isSubmitting)
                      ? _onSubmit
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    disabledBackgroundColor: _purple.withOpacity(0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          'Submit for Verification',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),

            // ── Bottom pill ──
            Center(
              child: Container(
                width: 80,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Pick image and upload ──
  Future<void> _pickAndUpload(String docType) async {
    // Show picker options
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Image Source',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF5E6F5),
                child: Icon(Icons.camera_alt, color: Color(0xFF6B0F6E)),
              ),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF5E6F5),
                child: Icon(Icons.photo_library, color: Color(0xFF6B0F6E)),
              ),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    if (source == null) return;

    // Pick image
    final file = await DocumentService.pickImage(
      fromCamera: source == ImageSource.camera,
    );
    if (file == null) return;

    setState(() {
      _selectedFiles[docType] = file;
      _uploading[docType] = true;
    });

    // Upload to Firestore
    final success = await DocumentService.uploadDocument(
      documentType: docType,
      imageFile: file,
      onError: (error) {
        setState(() => _uploading[docType] = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      },
    );

    setState(() {
      _uploading[docType] = false;
      _uploaded[docType] = success;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_labels[docType]} uploaded successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ── Submit all documents ──
  Future<void> _onSubmit() async {
    if (_selectedGender == 'male') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SheRide only accepts female drivers.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Update driver record in Firestore
      final db = FirebaseFirestore.instance;
      final auth = FirebaseAuth.instance;
      final uid = auth.currentUser?.uid;

      if (uid != null) {
        await db.collection('drivers').doc(uid).update({
          'gender': _selectedGender,
          'isVerified': false,
          'verificationStatus': 'pending',
          'documentsSubmitted': true,
          'documentsSubmittedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Submit error: $e');
    }

    setState(() => _isSubmitting = false);

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const PendingApprovalScreen()),
        (route) => false,
      );
    }
  }
}

// ── Gender chip widget ──
class _GenderChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDisabled;
  final VoidCallback onTap;

  const _GenderChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF6B0F6E)
              : isDisabled
              ? Colors.grey.shade100
              : const Color(0xFFF5E6F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? const Color(0xFF6B0F6E)
                : isDisabled
                ? Colors.grey.shade300
                : const Color(0xFF6B0F6E),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? Colors.white
                  : isDisabled
                  ? Colors.grey
                  : const Color(0xFF6B0F6E),
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : isDisabled
                    ? Colors.grey
                    : const Color(0xFF6B0F6E),
              ),
            ),
            if (isDisabled) ...[
              const SizedBox(width: 4),
              const Icon(Icons.block, color: Colors.red, size: 14),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Document tile ──
class _DocumentTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isUploaded;
  final bool isUploading;
  final File? selectedFile;
  final bool isCnic;
  final VoidCallback onPickImage;

  static const _purple = Color(0xFF6B0F6E);
  static const _lightPurple = Color(0xFFF5E6F5);

  const _DocumentTile({
    required this.title,
    required this.subtitle,
    required this.isUploaded,
    required this.isUploading,
    required this.selectedFile,
    required this.onPickImage,
    this.isCnic = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status circle
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isUploaded ? Colors.green : _purple,
                    width: 1.5,
                  ),
                  color: isUploaded ? Colors.green : Colors.white,
                ),
                child: isUploaded
                    ? const Icon(Icons.check, size: 13, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 14),

              // Title + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCnic) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.info_outline,
                            color: Colors.red,
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),

              // Upload button
              GestureDetector(
                onTap: isUploading ? null : onPickImage,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isUploaded ? Colors.green.shade50 : _lightPurple,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isUploaded ? Colors.green : _purple,
                      width: 1,
                    ),
                  ),
                  child: isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _purple,
                          ),
                        )
                      : Text(
                          isUploaded ? '✓ Done' : 'UPLOAD',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isUploaded ? Colors.green : _purple,
                          ),
                        ),
                ),
              ),
            ],
          ),

          // Preview thumbnail if file selected
          if (selectedFile != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  selectedFile!,
                  height: 80,
                  width: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
