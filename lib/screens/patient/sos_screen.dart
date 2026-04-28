import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;
  String _caregiverNumber = '123-456-7890';
  String _normalizedDialNumber = '1234567890';

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulse = Tween(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _loadCaregiverNumber();
  }

  Future<void> _loadCaregiverNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('patient_portal_mobile');
    if (saved == null || saved.trim().isEmpty || !mounted) return;
    final normalized = saved.replaceAll(RegExp(r'[^0-9+]'), '');
    setState(() {
      _caregiverNumber = saved;
      _normalizedDialNumber = normalized;
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _callForHelp() async {
    final uri = Uri(scheme: 'tel', path: _normalizedDialNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch phone call'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      body: Stack(
        children: [
          // Animated background rings
          Center(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  _Ring(radius: 160 * _pulse.value * 1.0, opacity: 0.05),
                  _Ring(radius: 140 * _pulse.value * 1.0, opacity: 0.08),
                  _Ring(radius: 120 * _pulse.value * 1.0, opacity: 0.12),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(children: [
              // Back button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // SOS Button
              GestureDetector(
                onTap: _callForHelp,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, child) => Transform.scale(scale: _pulse.value, child: child),
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFFFF1744), Color(0xFFB71C1C)],
                        center: Alignment(-0.3, -0.3),
                      ),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFFF1744).withOpacity(0.6), blurRadius: 40, spreadRadius: 10),
                      ],
                    ),
                    child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.sos_rounded, color: Colors.white, size: 80),
                      SizedBox(height: 8),
                      Text('CALL\nFOR HELP', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2, height: 1.1)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              const Text(
                'Tap the button above\nto call for help',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 18),
              ),
              const SizedBox(height: 16),
              Text(
                '📞  $_caregiverNumber',
                style: const TextStyle(color: Color(0xFFFF6E6E), fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: 1),
              ),
              const Spacer(),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double radius;
  final double opacity;
  const _Ring({required this.radius, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius,
      height: radius,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFF1744).withOpacity(opacity), width: 2),
      ),
    );
  }
}
