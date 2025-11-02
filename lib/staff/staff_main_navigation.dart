import 'package:flutter/material.dart';
import 'staff_dashboard.dart';
import 'staff_room_management.dart';
import 'staff_history.dart';
import '../account.dart';

class StaffMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;
  final String? email; // This is correct

  const StaffMainNavigation({
    super.key,
    this.userId,
    this.username,
    this.email, // This is correct
  });

  @override
  State<StaffMainNavigation> createState() => _StaffMainNavigationState();
}

class _StaffMainNavigationState extends State<StaffMainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[
    const StaffDashboard(),
    const StaffRoomManagement(),
    const StaffHistory(),
    Account(
      userId: widget.userId ?? 0,
      username: widget.username ?? 'Staff',
      // ✅ FIX: Check for null OR empty string
      email: (widget.email == null || widget.email!.isEmpty)
          ? 'no-email@provided.com'
          : widget.email!,
      role: 'staff',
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
            icon: Icon(Icons.door_sliding),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
