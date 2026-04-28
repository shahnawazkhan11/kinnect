import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../db/database_helper.dart';
import '../../models/memory.dart';
import '../../models/medication.dart';
import '../../screens/auth/local_auth_screen.dart';
import '../../screens/role_selector_screen.dart';
import 'add_memory_screen.dart';
import 'add_medication_screen.dart';

class CaregiverDashboard extends StatefulWidget {
  const CaregiverDashboard({super.key});

  @override
  State<CaregiverDashboard> createState() => _CaregiverDashboardState();
}

class _CaregiverDashboardState extends State<CaregiverDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Memory> _memories = [];
  List<Medication> _medications = [];
  int _logoTaps = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper.instance;
    final memories = await db.getMemories();
    final meds = await db.getMedications();
    if (mounted) setState(() { _memories = memories; _medications = meds; });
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
        title: const Text('Caregiver PIN', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 28, letterSpacing: 8),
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

  Future<void> _deleteMemory(int id) async {
    await DatabaseHelper.instance.deleteMemory(id);
    _loadData();
  }

  Future<void> _deleteMedication(int id) async {
    await DatabaseHelper.instance.deleteMedication(id);
    _loadData();
  }

  Future<void> _setPatientPortalNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final ctrl = TextEditingController(
      text: prefs.getString('patient_portal_mobile') ?? '',
    );

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Patient Portal Mobile',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter caregiver mobile number',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7043),
            ),
            onPressed: () async {
              final input = ctrl.text.trim();
              if (input.isEmpty) return;
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              await prefs.setString('patient_portal_mobile', input);
              if (!mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Patient portal mobile updated.'),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF13131F),
        elevation: 0,
        centerTitle: true,
        title: GestureDetector(
          onTap: _handleLogoTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF7043), Color(0xFFF4A261)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Text('Kinnect', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7043).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Caregiver', style: TextStyle(color: Color(0xFFFF7043), fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Set patient mobile',
            onPressed: _setPatientPortalNumber,
            icon: const Icon(Icons.phone_rounded, color: Colors.white70),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white70),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFF7043),
          labelColor: const Color(0xFFFF7043),
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(icon: Icon(Icons.photo_library_rounded), text: 'Memories'),
            Tab(icon: Icon(Icons.medication_rounded), text: 'Medications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MemoriesTab(memories: _memories, onDelete: _deleteMemory),
          _MedicationsTab(medications: _medications, onDelete: _deleteMedication),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF7043),
        foregroundColor: Colors.white,
        onPressed: () async {
          final idx = _tabController.index;
          if (idx == 0) {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMemoryScreen()));
          } else {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMedicationScreen()));
          }
          _loadData();
        },
        icon: const Icon(Icons.add),
        label: Text(_tabController.index == 0 ? 'Add Memory' : 'Add Medication'),
      ),
    );
  }
}

// ── Memories Tab ────────────────────────────────────────────────────────────
class _MemoriesTab extends StatelessWidget {
  final List<Memory> memories;
  final void Function(int) onDelete;
  const _MemoriesTab({required this.memories, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (memories.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.photo_album_outlined, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text('No memories yet.\nTap + to add one.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 16)),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: memories.length,
      itemBuilder: (ctx, i) {
        final m = memories[i];
        return Dismissible(
          key: Key('mem_${m.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.redAccent),
          ),
          onDismissed: (_) => onDelete(m.id!),
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C2E),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)],
            ),
            child: Row(children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
                child: Image.asset(
                  m.imagePath,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 100,
                    height: 100,
                    color: const Color(0xFF2A2A3E),
                    child: const Icon(Icons.image_not_supported_rounded, color: Colors.white24, size: 36),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.description, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500), maxLines: 3, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Text(m.createdAt.substring(0, 10), style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ]),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

// ── Medications Tab ──────────────────────────────────────────────────────────
class _MedicationsTab extends StatelessWidget {
  final List<Medication> medications;
  final void Function(int) onDelete;
  const _MedicationsTab({required this.medications, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (medications.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.medication_outlined, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text('No medications yet.\nTap + to add one.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 16)),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: medications.length,
      itemBuilder: (ctx, i) {
        final med = medications[i];
        return Dismissible(
          key: Key('med_${med.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.redAccent),
          ),
          onDismissed: (_) => onDelete(med.id!),
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C2E),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFFF7043).withOpacity(0.15),
                backgroundImage: med.imagePath != null ? AssetImage(med.imagePath!) : null,
                child: med.imagePath == null ? const Icon(Icons.medication_rounded, color: Color(0xFFFF7043), size: 28) : null,
              ),
              title: Text(med.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18)),
              subtitle: Text('⏰  ${med.time}', style: const TextStyle(color: Color(0xFFF4A261), fontSize: 14)),
            ),
          ),
        );
      },
    );
  }
}
