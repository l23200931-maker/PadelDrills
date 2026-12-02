import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/exercises_screen.dart';
import '../screens/routines_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/profile_screen.dart';

class PadelBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const PadelBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: const Color(0xFF91E650),
      unselectedItemColor: const Color(0xFF526A85),
      selectedFontSize: 12,
      unselectedFontSize: 11,
      elevation: 8,

      onTap: (index) {
        if (index == currentIndex) return;

        final pantallas = [
          const HomeScreen(),
          const ExercisesScreen(),
          const RoutinesScreen(),
          const ProgressScreen(),
          const ProfileScreen(),
        ];

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => pantallas[index],
          ),
        );
      },

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Inicio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.emoji_events_outlined),
          label: 'Ejercicios',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Rutinas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          label: 'Progreso',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Perfil',
        ),
      ],
    );
  }
}