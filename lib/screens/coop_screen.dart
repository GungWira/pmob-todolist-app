import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';
import 'history_screen.dart';
import 'kandang_screen.dart';
import 'profile_screen.dart';

class CoopScreen extends StatefulWidget {
  const CoopScreen({super.key});

  @override
  State<CoopScreen> createState() => _CoopScreenState();
}

class _CoopScreenState extends State<CoopScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [KandangScreen(), HistoryScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) =>
              setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.egg_outlined),
              selectedIcon: Icon(Icons.egg_rounded),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
