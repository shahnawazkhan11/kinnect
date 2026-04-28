import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SafeReturnScreen extends StatefulWidget {
  const SafeReturnScreen({super.key});

  @override
  State<SafeReturnScreen> createState() => _SafeReturnScreenState();
}

class _SafeReturnScreenState extends State<SafeReturnScreen> {
  String _caregiverNumber = '+1-123-456-7890';
  String _qrData = 'tel:+11234567890';

  @override
  void initState() {
    super.initState();
    _loadCaregiverNumber();
  }

  Future<void> _loadCaregiverNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final savedNumber = prefs.getString('patient_portal_mobile');
    if (savedNumber == null || savedNumber.trim().isEmpty || !mounted) return;
    final normalized = savedNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    setState(() {
      _caregiverNumber = savedNumber;
      _qrData = 'tel:$normalized';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF13131F),
        title: const Text('Safe Return QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 22)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Header icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF66BB6A)]),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: const Color(0xFF66BB6A).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: const Icon(Icons.qr_code_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              const Text(
                'If Found, Please Help',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Scan this code to contact\nmy family caregiver.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 17, height: 1.4),
              ),
              const SizedBox(height: 40),
              // QR Code
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 24, offset: const Offset(0, 8))],
                ),
                child: QrImageView(
                  data: _qrData,
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF1B5E20)),
                  dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF0D0D1A)),
                ),
              ),
              const SizedBox(height: 32),
              // Caregiver contact
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C2E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF66BB6A).withOpacity(0.3), width: 1.5),
                ),
                child: Column(children: [
                  const Text('Caregiver Contact', style: TextStyle(color: Colors.white54, fontSize: 13, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.phone_rounded, color: Color(0xFF66BB6A), size: 22),
                    const SizedBox(width: 10),
                    Text(_caregiverNumber, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),
              const Text(
                'This QR code encodes the caregiver\'s phone number.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontSize: 12),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
