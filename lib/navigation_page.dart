import 'package:flutter/material.dart';
import 'home_page.dart';
import 'historique_page.dart';
import 'traductions.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _ongletActuel = 0; // 0 = Scan, 1 = Historique
    int _versionHistorique = 0;
  

  @override
  Widget build(BuildContext context) {
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: estSombre ? const Color(0xFF0F172A) : const Color(0xFFF5F6F8),
      body: IndexedStack(
        index: _ongletActuel,
        children: [
          HomePage(),
          HistoriquePage(key: ValueKey(_versionHistorique)),
        ],
      ),
            bottomNavigationBar: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: estSombre ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BottomNavigationBar(
                    currentIndex: _ongletActuel,
                    onTap: (index) {
                      setState(() {
                        if (index == 1) {
                          _versionHistorique++;
                        }
                        _ongletActuel = index;
                      });
                    },
                    backgroundColor: estSombre ? const Color(0xFF1E293B) : Colors.white,
                    elevation: 0,
                    selectedItemColor: estSombre ? Colors.white : const Color(0xFF2D3748),
                    unselectedItemColor: Colors.grey,
                    items: [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.camera_alt_outlined),
                        activeIcon: const Icon(Icons.camera_alt),
                        label: tr(context, 'scan'),
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.history),
                        label: tr(context, 'historique_court'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}