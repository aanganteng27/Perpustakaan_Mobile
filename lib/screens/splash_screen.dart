import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'landing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2)); // efek splash

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Ambil data user langsung dari authProvider
    final user = authProvider.user;

    // Jika user tidak null dan memiliki ID, lanjut ke dashboard
    if (authProvider.isLoggedIn &&
        user['id'] != null &&
        user['id'].toString().isNotEmpty) {
      final userId = user['id'].toString();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(userId: userId)),
      );
    } else {
      // Jika belum login, arahkan ke landing screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }
}
