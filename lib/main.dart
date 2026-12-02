import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar las variables del archivo .env
  await dotenv.load(fileName: ".env");

  // Inicializar la conexion con Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const PadelDrillsApp());
}

class PadelDrillsApp extends StatelessWidget {
  const PadelDrillsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadelDrills',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF020D12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF91E650),
        ),
      ),

      home: const SplashScreen(),
    );
  }
}