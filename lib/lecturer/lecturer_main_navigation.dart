import 'package:flutter/material.dart';
import 'lecturer_dashboard.dart';
import 'check_request.dart'; // ✅ Import the correct page
import 'lecturer_history.dart';
import '../account.dart';

class LecturerMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;
  final String? email;

  const LecturerMainNavigation({
    super.key,
    this.userId,
    this.username,
    this.email,
  });

  @override
  State<LecturerMainNavigation> createState() => _LecturerMainNavigationState();
}

class _LecturerMainNavigationState extends State<LecturerMainNavigation> {
  int _selectedIndex = 0;

  // ✅ Page list is now in a getter and uses widget properties
  List<Widget> get _pages => <Widget>[
    const LecturerDashboard(),
    // ✅ Replaced placeholder with the actual CheckRequest page
    CheckRequest(userId: widget.userId ?? 0, role: 'lecturer'),
    const LecturerHistory(),
    Account(
      userId: widget.userId ?? 0,
      username: widget.username ?? 'Lecturer',
      email: (widget.email == null || widget.email!.isEmpty)
          ? 'no-email@provided.com'
          : widget.email!,
      role: 'lecturer',
    ),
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
        unselectedItemColor: const Color(0xFF587A7A),
        backgroundColor: const Color(0xFF95C6C9),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 15,
        ),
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
