import 'package:flutter/material.dart';
import 'lecturer_dashboard.dart';
import 'check_request.dart';
import 'lecturer_history.dart';
import '../account.dart';

class LecturerMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;

  const LecturerMainNavigation({super.key, this.userId, this.username});

  @override
  State<LecturerMainNavigation> createState() => _LecturerMainNavigationState();
}

class _LecturerMainNavigationState extends State<LecturerMainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[
    const LecturerDashboard(),
    const CheckRequest(),
    const LecturerHistory(),
    Account(username: widget.username ?? 'Lecturer', role: 'Lecturer'),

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

        // Style: Use white for selected item (matches AppBar title)
        selectedItemColor: Colors.white,
        // Style: Use dark teal for unselected items (from style guide)
        unselectedItemColor: const Color(0xFF587A7A),
        // Style: Match AppBar background color
        backgroundColor: const Color(0xFF95C6C9),

        // Style: Set bold for selected label
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        // Style: Set normal for unselected label
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 15,
        ),

        items: const [
          BottomNavigationBarItem(
            // FIX: Removed hardcoded color
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            // FIX: Removed hardcoded color
            icon: Icon(Icons.playlist_add_check),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            // FIX: Removed hardcoded color
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            // FIX: Removed hardcoded color
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
