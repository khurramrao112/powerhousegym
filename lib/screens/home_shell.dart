import 'package:flutter/material.dart';
import 'attendance_screen.dart';
import 'dashboard_screen.dart';
import 'member_form_screen.dart';
import 'members_screen.dart';
import 'settings_screen.dart';

/// Holds the bottom navigation bar (4 tabs).
/// Together with the Add/Edit form and Member Details this gives 6 screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = [
    'PowerHouse Gym',
    'Members',
    'Attendance',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(onGoTo: (i) => setState(() => _index = i)),
      const MembersScreen(),
      const AttendanceScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index]), centerTitle: true),
      body: pages[_index],
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.person_add),
              label: const Text('Add Member'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MemberFormScreen()),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Members'),
          NavigationDestination(
              icon: Icon(Icons.how_to_reg_outlined),
              selectedIcon: Icon(Icons.how_to_reg),
              label: 'Attendance'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings'),
        ],
      ),
    );
  }
}