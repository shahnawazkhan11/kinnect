import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../caregiver/caregiver_dashboard.dart';
import '../patient/patient_home_screen.dart';

class LocalAuthScreen extends StatefulWidget {
  const LocalAuthScreen({super.key});

  @override
  State<LocalAuthScreen> createState() => _LocalAuthScreenState();
}

class _LocalAuthScreenState extends State<LocalAuthScreen> {
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  bool _isLogin = true;
  bool _isPatient = true;
  bool _rememberMe = true;
  bool _obscurePin = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final pin = _pinCtrl.text.trim();
    if (name.isEmpty || pin.length != 4) {
      setState(() {
        _error = 'Enter name and a 4-digit PIN.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('local_auth_name');
    final savedPin = prefs.getString('local_auth_pin');

    if (_isLogin) {
      if (savedName == null || savedPin == null) {
        setState(() {
          _loading = false;
          _error = 'No local account found. Please register first.';
        });
        return;
      }
      if (savedName != name || savedPin != pin) {
        setState(() {
          _loading = false;
          _error = 'Invalid name or PIN.';
        });
        return;
      }
    } else {
      await prefs.setString('local_auth_name', name);
      await prefs.setString('local_auth_pin', pin);
    }

    await prefs.setBool('is_authenticated', true);
    await prefs.setString('role', _isPatient ? 'patient' : 'caregiver');
    await prefs.setBool('remember_me', _rememberMe);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            _isPatient ? const PatientHomeScreen() : const CaregiverDashboard(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F2FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE7E1F5)),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Text('EN', style: TextStyle(fontWeight: FontWeight.w600)),
                              SizedBox(width: 4),
                              Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF1D1B31),
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLogin ? 'Please sign in to continue' : 'Create account to continue',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF625F76), fontSize: 18),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE0D9F1)),
                    ),
                    child: Row(
                      children: [
                        _RoleToggle(
                          label: 'Patient',
                          icon: Icons.person_rounded,
                          selected: _isPatient,
                          onTap: () => setState(() => _isPatient = true),
                        ),
                        _RoleToggle(
                          label: 'Caregiver',
                          icon: Icons.groups_rounded,
                          selected: !_isPatient,
                          onTap: () => setState(() => _isPatient = false),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7B5EA7).withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0EAFE),
                                borderRadius: BorderRadius.circular(27),
                              ),
                              child: const Icon(Icons.lock_rounded, color: Color(0xFF7B5EA7)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isLogin ? 'Local Login' : 'Local Register',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF1D1B31),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 24,
                                    ),
                                  ),
                                  const Text(
                                    'Continue with your local account',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Color(0xFF6D6980), fontSize: 15),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text('Name', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _nameCtrl,
                          style: const TextStyle(color: Color(0xFF1D1B31), fontSize: 17),
                          decoration: InputDecoration(
                            hintText: 'Enter your name',
                            hintStyle: const TextStyle(color: Color(0xFF8F8A9E), fontSize: 17),
                            prefixIcon: const Icon(Icons.person_outline_rounded),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE4DFF0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE4DFF0)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('4-digit PIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _pinCtrl,
                          maxLength: 4,
                          obscureText: _obscurePin,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Color(0xFF1D1B31), letterSpacing: 3, fontSize: 17),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'Enter 4-digit PIN',
                            hintStyle: const TextStyle(color: Color(0xFF8F8A9E), fontSize: 17),
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscurePin = !_obscurePin),
                              icon: Icon(
                                _obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              ),
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE4DFF0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE4DFF0)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v ?? false),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            ),
                            const Expanded(
                              child: Text(
                                'Remember me',
                                style: TextStyle(fontSize: 15, color: Color(0xFF4C495C)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Use your registered 4-digit PIN.')),
                                );
                              },
                              child: const Text('Forgot PIN?', style: TextStyle(color: Color(0xFF6A4FC9))),
                            ),
                          ],
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 6),
                          Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                        ],
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6F4FD6),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(_isLogin ? 'Log In' : 'Register', style: const TextStyle(fontSize: 22)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE7E3F2)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.verified_user_outlined, size: 20, color: Color(0xFF6C6780)),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Your data stays secure on this device',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Color(0xFF5D596E), fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isLogin ? 'Don\'t have an account? ' : 'Already have an account? ',
                        style: const TextStyle(color: Color(0xFF4C495C), fontSize: 16),
                      ),
                      GestureDetector(
                        onTap: _loading
                            ? null
                            : () => setState(() {
                                  _isLogin = !_isLogin;
                                  _error = null;
                                }),
                        child: Text(
                          _isLogin ? 'Register' : 'Login',
                          style: const TextStyle(
                            color: Color(0xFF6A4FC9),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFF1EBFF) : Colors.white;
    final border = selected ? const Color(0xFF6F4FD6) : const Color(0x00FFFFFF);
    final text = selected ? const Color(0xFF6A4FC9) : const Color(0xFF242137);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: text),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
