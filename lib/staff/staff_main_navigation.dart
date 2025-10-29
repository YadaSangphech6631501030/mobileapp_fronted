import 'package:flutter/material.dart';
import 'staff_dashboard.dart';
import 'staff_room_management.dart';
import 'staff_history.dart';
import '../account.dart';

class StaffMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;

  const StaffMainNavigation({super.key, this.userId, this.username});

  @override
  State<StaffMainNavigation> createState() => _StaffMainNavigationState();
}

class _StaffMainNavigationState extends State<StaffMainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[
    const StaffDashboard(),
    const StaffRoomManagement(),
    const StaffHistory(),
    Account(username: widget.username ?? 'Staff'),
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
            icon: Icon(Icons.door_sliding, color: Colors.white),
            label: 'Rooms',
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
