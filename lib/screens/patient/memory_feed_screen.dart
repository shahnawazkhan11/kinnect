import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../db/database_helper.dart';
import '../../models/memory.dart';

class MemoryFeedScreen extends StatefulWidget {
  const MemoryFeedScreen({super.key});

  @override
  State<MemoryFeedScreen> createState() => _MemoryFeedScreenState();
}

class _MemoryFeedScreenState extends State<MemoryFeedScreen> {
  List<Memory> _memories = [];
  final FlutterTts _tts = FlutterTts();
  int? _playingId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMemories();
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
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _playingId = null);
    });
  }

  Future<void> _loadMemories() async {
    final mems = await DatabaseHelper.instance.getMemories();
    if (mounted) setState(() { _memories = mems; _loading = false; });
  }

  Future<void> _speak(Memory m) async {
    if (_playingId == m.id) {
      await _tts.stop();
      setState(() => _playingId = null);
      return;
    }
    setState(() => _playingId = m.id);
    await _tts.speak(m.description);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF13131F),
        title: const Text('My Memories', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 22)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7B5EA7)))
          : _memories.isEmpty
              ? const Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.photo_album_outlined, size: 80, color: Colors.white24),
                    SizedBox(height: 20),
                    Text('No memories added yet.', style: TextStyle(color: Colors.white54, fontSize: 20)),
                    SizedBox(height: 8),
                    Text('Ask your caregiver to add some!', style: TextStyle(color: Colors.white38, fontSize: 16)),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _memories.length,
                  itemBuilder: (ctx, i) => _MemoryTile(
                    memory: _memories[i],
                    isPlaying: _playingId == _memories[i].id,
                    onTap: () => _speak(_memories[i]),
                  ),
                ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final Memory memory;
  final bool isPlaying;
  final VoidCallback onTap;
  const _MemoryTile({required this.memory, required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C2E),
          borderRadius: BorderRadius.circular(28),
          border: isPlaying ? Border.all(color: const Color(0xFF7B5EA7), width: 2.5) : null,
          boxShadow: [BoxShadow(color: isPlaying ? const Color(0xFF7B5EA7).withOpacity(0.3) : Colors.black.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Image.file(
              File(memory.imagePath),
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 200,
                color: const Color(0xFF2A2A3E),
                child: const Icon(Icons.image_not_supported_rounded, color: Colors.white24, size: 64),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Expanded(
                child: Text(
                  memory.description,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500, height: 1.3),
                ),
              ),
              const SizedBox(width: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey(isPlaying),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isPlaying ? const Color(0xFF7B5EA7) : const Color(0xFF7B5EA7).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 16),
            child: Text(
              isPlaying ? '🔊 Reading aloud...' : 'Tap to hear this memory',
              style: TextStyle(color: isPlaying ? const Color(0xFF7B5EA7) : Colors.white38, fontSize: 14),
            ),
          ),
        ]),
      ),
    );
  }
}
