import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../db/database_helper.dart';
import '../../models/medication.dart';
import '../../screens/auth/local_auth_screen.dart';
import '../../screens/role_selector_screen.dart';
import 'memory_feed_screen.dart';
import 'face_scan_screen.dart';
import 'sos_screen.dart';
import 'safe_return_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _logoTaps = 0;
  final FlutterTts _tts = FlutterTts();

  // Demo alarm state
  bool _showAlarmOverlay = false;
  Medication? _alarmMed;

  @override
  void initState() {
    super.initState();
    _configureTts();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _configureTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
  }

  void _handleLogoTap() {
    _logoTaps++;
    if (_logoTaps >= 5) {
      _logoTaps = 0;
      _showPinDialog();
    }
  }

  void _showPinDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Caregiver Access', style: TextStyle(color: Colors.white, fontSize: 18)),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 28, letterSpacing: 10),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            counterText: '',
            hintText: '••••',
            hintStyle: TextStyle(color: Colors.white30),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF7B5EA7))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFF4A261))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B5EA7)),
            onPressed: () {
              if (ctrl.text == '1234') {
                Navigator.pop(ctx);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.redAccent),
                );
              }
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
  }

  Future<void> _triggerDemoAlarm() async {
    final med = await DatabaseHelper.instance.getFirstMedication();
    setState(() {
      _alarmMed = med;
      _showAlarmOverlay = true;
    });
    await _tts.speak('Time to take your medication. ${med?.name ?? ""}. Please take it now.');
  }

  void _dismissAlarm() {
    _tts.stop();
    setState(() => _showAlarmOverlay = false);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', false);
    await prefs.remove('role');
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LocalAuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Header with logo tap area
                  Row(children: [
                    GestureDetector(
                      onTap: _handleLogoTap,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7B5EA7), Color(0xFF4FC3F7)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 28),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Good day!', style: TextStyle(color: Colors.white70, fontSize: 16)),
                        Text('Kinnect', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                      ]),
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                    ),
                  ]),
                  const SizedBox(height: 32),
                  const Text(
                    'How can I\nhelp you?',
                    style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, height: 1.1),
                  ),
                  const SizedBox(height: 32),
                  // Main action grid
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _PatientButton(
                          icon: Icons.photo_library_rounded,
                          label: 'My\nMemories',
                          color1: const Color(0xFF7B5EA7),
                          color2: const Color(0xFF9B7AFF),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemoryFeedScreen())),
                        ),
                        _PatientButton(
                          icon: Icons.face_retouching_natural,
                          label: 'Who Is\nThis?',
                          color1: const Color(0xFF1565C0),
                          color2: const Color(0xFF4FC3F7),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FaceScanScreen())),
                        ),
                        _PatientButton(
                          icon: Icons.sos_rounded,
                          label: 'SOS\nHelp!',
                          color1: const Color(0xFFB71C1C),
                          color2: const Color(0xFFEF5350),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen())),
                        ),
                        _PatientButton(
                          icon: Icons.qr_code_rounded,
                          label: 'My\nQR Code',
                          color1: const Color(0xFF1B5E20),
                          color2: const Color(0xFF66BB6A),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafeReturnScreen())),
                        ),
                      ],
                    ),
                  ),
                  // Hidden demo alarm button
                  Center(
                    child: TextButton(
                      onPressed: _triggerDemoAlarm,
                      child: const Text('· demo alarm ·', style: TextStyle(color: Colors.white12, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          // Alarm overlay
          if (_showAlarmOverlay) _buildAlarmOverlay(),
        ],
      ),
    );
  }

  Widget _buildAlarmOverlay() {
    return GestureDetector(
      onTap: _dismissAlarm,
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.alarm_rounded, color: Color(0xFFF4A261), size: 80),
            const SizedBox(height: 24),
            const Text('Medication Time!', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            if (_alarmMed != null) ...[
              Text(_alarmMed!.name, style: const TextStyle(color: Color(0xFFF4A261), fontSize: 24, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Scheduled: ${_alarmMed!.time}', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 24),
              if (_alarmMed!.imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(File(_alarmMed!.imagePath!), height: 150, fit: BoxFit.cover),
                ),
            ] else
              const Text('Please take your medication.', style: TextStyle(color: Colors.white70, fontSize: 18)),
            const SizedBox(height: 40),
            const Text('Tap anywhere to dismiss', style: TextStyle(color: Colors.white38, fontSize: 14)),
          ]),
        ),
      ),
    );
  }
}

// ── Big Patient Button ───────────────────────────────────────────────────────
class _PatientButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color1, color2;
  final VoidCallback onTap;
  const _PatientButton({required this.icon, required this.label, required this.color1, required this.color2, required this.onTap});

  @override
  State<_PatientButton> createState() => _PatientButtonState();
}

class _PatientButtonState extends State<_PatientButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween(begin: 1.0, end: 0.95).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [widget.color1, widget.color2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: widget.color1.withOpacity(0.5), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.icon, color: Colors.white, size: 52),
            const SizedBox(height: 12),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, height: 1.2),
            ),
          ]),
        ),
      ),
    );
  }
}
