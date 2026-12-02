import 'package:flutter/material.dart';

import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();

  int paginaActual = 0;

  static const Color fondo = Color(0xFF020D12);
  static const Color verde = Color(0xFF91E650);

  final List<Map<String, String>> paginas = [
    {
      'titulo': 'Encuentra tu\npróximo ejercicio',
      'descripcion': 'Explora ejercicios de pádel organizados por nivel, técnica y objetivo.',
      'imagen': 'assets/images/onboarding1.png',
    },
    {
      'titulo': 'Entrena a tu\nmanera',
      'descripcion': 'Crea rutinas, completa ejercicios y lleva un registro de tu progreso.',
      'imagen': 'assets/images/onboarding2.png',
    },
    {
      'titulo': 'Mejora tu\njuego',
      'descripcion': 'Desarrolla tus habilidades y conviértete en un mejor jugador de pádel.',
      'imagen': 'assets/images/onboarding3.png',
    },
  ];

  void siguientePagina() {
    if (paginaActual < paginas.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      terminarOnboarding();
    }
  }

  void terminarOnboarding() {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginScreen(),
    ),
  );
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: Stack(
        children: [
          // IMÁGENES DE FONDO
          PageView.builder(
            controller: _controller,
            itemCount: paginas.length,
            onPageChanged: (index) {
              setState(() {
                paginaActual = index;
              });
            },
            itemBuilder: (context, index) {
              final pagina = paginas[index];

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Imagen de fondo
                  Image.asset(
                    pagina['imagen']!,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(color: fondo);
                    },
                  ),

                  // Oscurecimiento para leer los textos
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0x22020D12),
                          Color(0x77020D12),
                          Color(0xFF020D12),
                        ],
                        stops: [0.0, 0.45, 0.75, 1.0],
                      ),
                    ),
                  ),

                  // TÍTULO Y DESCRIPCIÓN MÁS ABAJO
                  Align(
                    alignment: const Alignment(0, 0.42),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pagina['titulo']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                          ),

                          const SizedBox(height: 22),

                          Text(
                            pagina['descripcion']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // INDICADORES Y BOTONES
          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                // Tres puntitos verdes
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(paginas.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: paginaActual == index ? 14 : 12,
                      height: paginaActual == index ? 14 : 12,
                      decoration: BoxDecoration(
                        color: paginaActual == index
                            ? verde
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(color: verde, width: 2),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 30),

                // BOTÓN SIGUIENTE / COMENZAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: siguientePagina,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verde,
                        foregroundColor: fondo,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        paginaActual == paginas.length - 1
                            ? 'Comenzar'
                            : 'Siguiente',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // BOTÓN OMITIR
                TextButton(
                  onPressed: terminarOnboarding,
                  child: const Text(
                    'Omitir',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
