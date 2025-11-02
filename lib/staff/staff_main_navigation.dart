import 'package:flutter/material.dart';
import 'staff_dashboard.dart';
import 'staff_room_management.dart';
import 'staff_history.dart'; // ✅ Make sure this is imported
import '../account.dart';

class StaffMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;
  final String? email;

  const StaffMainNavigation({
    super.key,
    this.userId,
    this.username,
    this.email,
  });

  @override
  State<StaffMainNavigation> createState() => _StaffMainNavigationState();
}

class _StaffMainNavigationState extends State<StaffMainNavigation> {
  int _selectedIndex = 0;

  // ✅ FIX: Page list is now a getter to correctly pass widget.userId
  List<Widget> get _pages => <Widget>[
    const StaffDashboard(),
    // ✅ FIX: Removed extra comma
    StaffRoomManagement(userId: widget.userId ?? 0),
    StaffHistory(userId: widget.userId ?? 0),
    Account(
      userId: widget.userId ?? 0,
      username: widget.username ?? 'Staff',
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
      // ✅ FIX: Use the _pages getter
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color(0xFF587A7A),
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
