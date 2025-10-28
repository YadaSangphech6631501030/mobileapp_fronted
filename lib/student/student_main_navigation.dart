import 'package:flutter/material.dart';

import 'student_browse_room_lists.dart';
import 'request_status.dart';
import 'student_history.dart';
import '../account.dart';

class StudentMainNavigation extends StatefulWidget {
  const StudentMainNavigation({super.key});

  @override
  State<StudentMainNavigation> createState() => _StudentMainNavigationState();
}

class _StudentMainNavigationState extends State<StudentMainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    StudentBrowseRoomLists(), // Index 0
    RequestStatusPage(), // Index 1
    StudentHistoryPage(), // Index 2
    Account(), // Index 3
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
          BottomNavigationBarItem(
            icon: Icon(Icons.meeting_room),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pending_actions),
            label: 'Status',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

class StudentBrowseRoomLists extends StatelessWidget {
  const StudentBrowseRoomLists({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Browse Rooms')),
      body: const Center(child: Text('Student Browse Rooms Page')),
    );
  }
}

class RequestStatusPage extends StatelessWidget {
  const RequestStatusPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Status')),
      body: const Center(child: Text('Request Status Page')),
    );
  }
}

class StudentHistoryPage extends StatelessWidget {
  const StudentHistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student History')),
      body: const Center(child: Text('Student History Page')),
    );
  }
}
