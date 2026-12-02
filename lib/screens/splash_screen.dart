import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      // Comprobar si el usuario tiene una sesion activa
      final tieneSesion = _authService.tieneSesionActiva();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => tieneSesion
              ? const HomeScreen()
              : const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020D12),

      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Logo de PadelDrills
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 350,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 50),

              // Indicador de carga
              const CircularProgressIndicator(
                color: Color(0xFF91E650),
              ),
            ],
          ),
        ),
      ),
    );
  }
}