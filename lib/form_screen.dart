import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  // Controllers to read text field values
  final _nameController    = TextEditingController();
  final _emailController   = TextEditingController();
  final _collegeController = TextEditingController();
  final _branchController  = TextEditingController();
  final _whyController     = TextEditingController();

  // Track loading state
  bool _isLoading = false;

  // Track success state
  bool _submitted = false;

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── SUBMIT FUNCTION ──────────────────────────────────────────
  Future<void> _submitForm() async {
    // Validate all fields first
    if (!_formKey.currentState!.validate()) return;

    // Show loading spinner
    setState(() => _isLoading = true);

    try {
      // Save to Firestore collection 'applications'
      // Each document gets a unique auto-generated ID
      await _firestore.collection('applications').add({
        'name':      _nameController.text.trim(),
        'email':     _emailController.text.trim(),
        'college':   _collegeController.text.trim(),
        'branch':    _branchController.text.trim(),
        'why_join':  _whyController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(), // Server time
        'team':      'Nougat Flutter',
      });

      // Show success state
      setState(() {
        _isLoading  = false;
        _submitted  = true;
      });

    } catch (e) {
      // Show error if Firestore write fails
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ── DISPOSE CONTROLLERS ──────────────────────────────────────
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _collegeController.dispose();
    _branchController.dispose();
    _whyController.dispose();
    super.dispose();
  }

  // ── BUILD ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // If submitted, show success screen
    if (_submitted) return _buildSuccessScreen();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFF1DB954), shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_note, color: Colors.black, size: 16),
            ),
            const SizedBox(width: 10),
            const Text('HackSlash — Nougat Team',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Heading ────────────────────────────────────────
              const Text('Induction Application',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Flutter Development Team · NIT Patna',
                style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
              const SizedBox(height: 28),

              // ── Name Field ─────────────────────────────────────
              _buildLabel('Full Name'),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(hintText: 'e.g. Rahul Sharma', hintStyle: TextStyle(color: Color(0xFF535353))),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),

              // ── Email Field ────────────────────────────────────
              _buildLabel('Email Address'),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(hintText: 'e.g. rahul@gmail.com', hintStyle: TextStyle(color: Color(0xFF535353))),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── College Field ──────────────────────────────────
              _buildLabel('College / Institution'),
              TextFormField(
                controller: _collegeController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(hintText: 'e.g. NIT Patna', hintStyle: TextStyle(color: Color(0xFF535353))),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'College is required' : null,
              ),
              const SizedBox(height: 16),

              // ── Branch Field ───────────────────────────────────
              _buildLabel('Branch & Year'),
              TextFormField(
                controller: _branchController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(hintText: 'e.g. CSE - 1st Year', hintStyle: TextStyle(color: Color(0xFF535353))),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Branch is required' : null,
              ),
              const SizedBox(height: 16),

              // ── Why Join Field ─────────────────────────────────
              _buildLabel('Why do you want to join Nougat?'),
              TextFormField(
                controller: _whyController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Write 2-3 sentences about your motivation...',
                  hintStyle: TextStyle(color: Color(0xFF535353)),
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'This field is required';
                  if (v.trim().split(' ').length < 10) return 'Please write at least 10 words';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // ── Submit Button ──────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DB954),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    disabledBackgroundColor: const Color(0xFF1DB954).withOpacity(0.5),
                  ),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black, strokeWidth: 2)
                    : const Text('Submit Application',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── HELPER: Label widget ──────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }

  // ── SUCCESS SCREEN ────────────────────────────────────────────
  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(color: Color(0xFF1DB954), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.black, size: 48),
              ),
              const SizedBox(height: 24),
              const Text('Application Submitted!',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const Text('Your data has been saved to Firebase Firestore. Good luck with your HackSlash induction!',
                style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 15),
                textAlign: TextAlign.center),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () => setState(() {
                  _submitted = false;
                  _nameController.clear();
                  _emailController.clear();
                  _collegeController.clear();
                  _branchController.clear();
                  _whyController.clear();
                }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1DB954),
                  side: const BorderSide(color: Color(0xFF1DB954)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text('Submit Another'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
