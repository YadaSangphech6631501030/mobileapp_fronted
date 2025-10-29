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

  List<Widget> get _pages => <Widget>[
    const StudentBrowseRoomLists(), // from student_browse_room_lists.dart
    RequestStatus(userId: widget.userId ?? 1, role: 'student'),
    const StudentHistory(), // from student_history.dart
    Account(username: widget.username ?? 'Student'), // from account.dart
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
            icon: Icon(Icons.meeting_room, color: Colors.white),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pending_actions, color: Colors.white),
            label: 'Status',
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
