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
    Account(username: widget.username ?? 'Lecturer'),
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
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.teal.shade100,
        backgroundColor: Colors.teal,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, color: Colors.white),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_add_check, color: Colors.white),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history, color: Colors.white),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, color: Colors.white),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
