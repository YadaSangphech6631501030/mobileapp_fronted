// lib/student/student_main_navigation.dart

import 'package:flutter/material.dart';
import 'student_browse_room_lists.dart';
import 'request_status.dart';
import 'student_history.dart';
import '../account.dart';

class StudentMainNavigation extends StatefulWidget {
  final int? userId;
  final String? username;
  final String? email;

  const StudentMainNavigation({
    super.key,
    this.userId,
    this.username,
    this.email,
  });

  @override
  State<StudentMainNavigation> createState() => _StudentMainNavigationState();
}

class _StudentMainNavigationState extends State<StudentMainNavigation> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    debugPrint("StudentMainNavigation initialized (userId: ${widget.userId})");

    _pages = <Widget>[
      StudentBrowseRoomLists(userId: widget.userId ?? 0),
      RequestStatus(userId: widget.userId ?? 0, role: 'student'),
      StudentHistory(userId: widget.userId ?? 0),
      Account(
        userId: widget.userId ?? 0,
        username: widget.username ?? 'Student',
        email: (widget.email == null || widget.email!.isEmpty)
            ? 'no-email@provided.com'
            : widget.email!,
        role: 'student',
      ),
    ];

    // Optional: Auto-refresh หน้าแรกทันที
    Future.microtask(() {
      setState(() {
        _selectedIndex = 0;
      });
    });
  }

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
          BottomNavigationBarItem(
            icon: Icon(Icons.meeting_room),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pending_actions),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
