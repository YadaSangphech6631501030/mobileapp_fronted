import 'package:flutter/material.dart';
import 'lecturer_dashboard.dart';
import 'check_request.dart';
import 'lecturer_history.dart';
import '../account.dart';

class LecturerMainNavigation extends StatefulWidget {
  const LecturerMainNavigation({super.key});

  @override
  State<LecturerMainNavigation> createState() => _LecturerMainNavigationState();
}

class _LecturerMainNavigationState extends State<LecturerMainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    LecturerDashboard(),
    CheckRequest(),
    LecturerHistory(),
    Account(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF587A7A),
        unselectedItemColor: Colors.grey[600],
        backgroundColor: const Color(0xFF8FBCBB),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_add_check),
            label: 'Requests',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
