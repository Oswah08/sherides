import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home.dart';

class TrustedContactsScreen extends StatefulWidget {
  final String role;
  final String firstName;
  final String lastName;

  const TrustedContactsScreen({
    super.key,
    required this.role,
    required this.firstName,
    required this.lastName,
  });

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  static const _purple = Color(0xFF6C0A5A);

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final List<Map<String, String>> _contacts = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    setState(() => _isSaving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null && _contacts.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'trustedContacts': _contacts,
          'role': widget.role,
        });
      }
    } catch (e) {
      print('Save contacts error: $e');
    }

    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contacts saved! Navigating to home...'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _addContact() {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in name and phone')),
      );
      return;
    }
    setState(() {
      _contacts.add({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
      });
      _nameController.clear();
      _phoneController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _purple),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Trusted Contacts',
          style: TextStyle(color: _purple, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _purple.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, color: _purple),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Add people who can track your rides for safety',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Name field ──
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Contact Name',
                labelStyle: const TextStyle(color: _purple),
                prefixIcon: const Icon(Icons.person_outline, color: _purple),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Phone field ──
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                labelStyle: const TextStyle(color: _purple),
                prefixIcon: const Icon(Icons.phone_outlined, color: _purple),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Add button ──
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _addContact,
                icon: const Icon(Icons.add, color: _purple),
                label: const Text(
                  'Add Contact',
                  style: TextStyle(color: _purple),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _purple),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Contacts list ──
            if (_contacts.isNotEmpty) ...[
              const Text(
                'Added Contacts',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: _contacts.length,
                  itemBuilder: (_, i) {
                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFF5E6F5),
                        child: Icon(Icons.person, color: _purple),
                      ),
                      title: Text(_contacts[i]['name'] ?? ''),
                      subtitle: Text(_contacts[i]['phone'] ?? ''),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => setState(() => _contacts.removeAt(i)),
                      ),
                    );
                  },
                ),
              ),
            ] else
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 60,
                        color: Colors.black12,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No contacts added yet',
                        style: TextStyle(color: Colors.black38),
                      ),
                    ],
                  ),
                ),
              ),

            // ── Save & Continue ──
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveAndContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : const Text(
                        'Save & Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
