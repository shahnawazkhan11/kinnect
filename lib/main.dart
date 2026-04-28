import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/auth/local_auth_screen.dart';
import 'screens/role_selector_screen.dart';
import 'screens/caregiver/caregiver_dashboard.dart';
import 'screens/patient/patient_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const KinnectApp());
}

class KinnectApp extends StatelessWidget {
  const KinnectApp({super.key});

  Future<Widget> _resolveHome() async {
    final prefs = await SharedPreferences.getInstance();
    final isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    if (!isAuthenticated) {
      return const LocalAuthScreen();
    }

    final role = prefs.getString('role');
    if (role == 'caregiver') return const CaregiverDashboard();
    if (role == 'patient') return const PatientHomeScreen();
    return const RoleSelectorScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kinnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7B5EA7),
          brightness: Brightness.dark,
        ).copyWith(
          surface: const Color(0xFF13131F),
          onSurface: Colors.white,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'sans-serif', color: Colors.white, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1C1C2E),
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: FutureBuilder<Widget>(
        future: _resolveHome(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              backgroundColor: Color(0xFF0D0D1A),
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!;
        },
      ),
    );
  }
}
