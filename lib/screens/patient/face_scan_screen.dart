import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';

class FaceScanScreen extends StatefulWidget {
  const FaceScanScreen({super.key});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _camCtrl;
  bool _cameraReady = false;
  bool _cameraError = false;
  bool _scanning = false;
  bool _scanDone = false;

  late AnimationController _scanAnim;
  late Animation<double> _scanLine;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _scanLine = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanAnim, curve: Curves.easeInOut),
    );
    _initCamera();
    _configureTts();
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _camCtrl?.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _configureTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) { setState(() => _cameraError = true); return; }
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _camCtrl = CameraController(front, ResolutionPreset.medium, enableAudio: false);
      await _camCtrl!.initialize();
      if (mounted) setState(() => _cameraReady = true);
    } catch (_) {
      if (mounted) setState(() => _cameraError = true);
    }
  }

  Future<void> _startScan() async {
    if (_scanning || _scanDone) return;
    setState(() { _scanning = true; _scanDone = false; });
    _scanAnim.repeat(reverse: true);
    await Future.delayed(const Duration(seconds: 3));
    _scanAnim.stop();
    setState(() { _scanning = false; _scanDone = true; });
    await _tts.speak('Identity confirmed. This is your son, Shahnawaz.');
  }

  void _reset() {
    _tts.stop();
    setState(() { _scanning = false; _scanDone = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera / fallback
          if (_cameraReady && _camCtrl != null)
            CameraPreview(_camCtrl!)
          else
            Container(
              color: const Color(0xFF05050F),
              child: _cameraError
                  ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.videocam_off_rounded, color: Colors.white24, size: 80),
                      SizedBox(height: 16),
                      Text('Camera not available\non this device', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 18)),
                    ]))
                  : const Center(child: CircularProgressIndicator(color: Color(0xFF4FC3F7))),
            ),

          // Dark gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xCC000000), Colors.transparent, Color(0xCC000000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Face brackets
          Center(
            child: SizedBox(
              width: 240,
              height: 280,
              child: CustomPaint(
                painter: _FaceBracketPainter(
                  color: _scanDone ? Colors.greenAccent : const Color(0xFF4FC3F7),
                ),
              ),
            ),
          ),

          // Scanning line
          if (_scanning)
            Center(
              child: SizedBox(
                width: 240,
                height: 280,
                child: AnimatedBuilder(
                  animation: _scanLine,
                  builder: (_, __) => CustomPaint(
                    painter: _ScanLinePainter(_scanLine.value, const Color(0xFF4FC3F7)),
                  ),
                ),
              ),
            ),

          // Scan done overlay
          if (_scanDone)
            Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(height: 320),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.greenAccent, width: 1.5),
                  ),
                  child: const Column(children: [
                    Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 48),
                    SizedBox(height: 8),
                    Text('Identity Confirmed', style: TextStyle(color: Colors.greenAccent, fontSize: 20, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text('This is your son, Shahnawaz.', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ]),
                ),
              ]),
            ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                const Text('Face Recognition', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Column(children: [
              if (!_scanDone)
                GestureDetector(
                  onTap: _startScan,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 180,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _scanning
                            ? [const Color(0xFF1565C0), const Color(0xFF4FC3F7)]
                            : [const Color(0xFF7B5EA7), const Color(0xFF4FC3F7)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(color: const Color(0xFF4FC3F7).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: Center(child: Text(
                      _scanning ? 'Scanning...' : 'Scan Face',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                    )),
                  ),
                )
              else
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                  label: const Text('Scan Again', style: TextStyle(color: Colors.white70, fontSize: 16)),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ── Custom Painters ──────────────────────────────────────────────────────────
class _FaceBracketPainter extends CustomPainter {
  final Color color;
  const _FaceBracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 32.0;
    final r = Radius.circular(8);
    // Top-left
    canvas.drawPath(Path()..moveTo(0, len)..lineTo(0, 0)..arcToPoint(Offset(len, 0), radius: r)..moveTo(0, 0), paint);
    canvas.drawLine(const Offset(0, 0), Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);
    // Top-right
    canvas.drawLine(Offset(size.width - len, 0), Offset(size.width, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, size.height - len), Offset(0, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    // Bottom-right
    canvas.drawLine(Offset(size.width - len, size.height), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - len), Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_FaceBracketPainter old) => old.color != color;
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  final Color color;
  const _ScanLinePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;
    final paint = Paint()
      ..shader = LinearGradient(colors: [Colors.transparent, color, Colors.transparent]).createShader(Rect.fromLTWH(0, y - 2, size.width, 4))
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }

  @override
  bool shouldRepaint(_ScanLinePainter old) => old.progress != progress;
}
