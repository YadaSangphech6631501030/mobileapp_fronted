// lib/student/student_main_navigation.dart

import 'package:flutter/material.dart';
import 'student_browse_room_lists.dart';
import 'request_status.dart';
import 'student_history.dart';
import '../account.dart';

class StudentMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;

  const StudentMainNavigation({super.key, this.userId, this.username});

  @override
  State<StudentMainNavigation> createState() => _StudentMainNavigationState();
}

class _StudentMainNavigationState extends State<StudentMainNavigation> {
  int _selectedIndex = 0;

  // --- FIX: This list is now built in initState ---
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // --- FIX: Pass the userId to the pages that need it ---
    _pages = <Widget>[
      StudentBrowseRoomLists(userId: widget.userId ?? 1), // Pass userId
      RequestStatus(userId: widget.userId ?? 1, role: 'student'),
      const StudentHistory(),
      Account(username: widget.username ?? 'Student', role: 'student'),

    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- FIX: Use _pages from state ---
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
            icon: Icon(Icons.meeting_room),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            // FIX: Removed hardcoded color
            icon: Icon(Icons.pending_actions),
            label: 'Status',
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
