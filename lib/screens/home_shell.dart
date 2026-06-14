import 'package:flutter/material.dart';

import 'history_screen.dart';
import 'manage_screen.dart';
import 'quests_screen.dart';
import 'shop_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    QuestsScreen(),
    ShopScreen(),
    HistoryScreen(),
    ManageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.fort_outlined), label: 'Quests'),
          NavigationDestination(
              icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined), label: 'Chronicle'),
          NavigationDestination(
              icon: Icon(Icons.build_outlined), label: 'Forge'),
        ],
      ),
    );
  }
}
