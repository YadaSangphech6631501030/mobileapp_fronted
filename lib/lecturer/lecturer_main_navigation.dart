import 'package:flutter/material.dart';

// 1. Import pages from the 'lecturer' directory
import 'lecturer_dashboard.dart';
import 'check_request.dart';
import 'lecturer_history.dart';

// 2. Import 'account.dart' by going UP one directory
import '../account.dart';

class LecturerMainNavigation extends StatefulWidget {
  const LecturerMainNavigation({super.key});

  @override
  State<LecturerMainNavigation> createState() => _LecturerMainNavigationState();
}

class _LecturerMainNavigationState extends State<LecturerMainNavigation> {
  // 3. Default to the 'Home' tab
  int _selectedIndex = 0;

  // 4. List of all the pages for the Lecturer
  //    (Ensure class names match your files)
  static const List<Widget> _pages = <Widget>[
    LecturerDashboard(), // Index 0
    CheckRequestPage(), // Index 1
    LecturerHistoryPage(), // Index 2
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
        selectedItemColor: const Color(0xFF587A7A), // Consistent styling
        unselectedItemColor: Colors.grey[600],
        backgroundColor: const Color(0xFF8FBCBB),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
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

// --- TEMPORARY PLACEHOLDER WIDGETS ---
// You can delete these once you have created your real pages.

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lecturer Dashboard')),
      body: const Center(child: Text('Lecturer Dashboard Page')),
    );
  }
}

class CheckRequestPage extends StatelessWidget {
  const CheckRequestPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check Requests')),
      body: const Center(child: Text('Check Requests Page')),
    );
  }
}

class LecturerHistoryPage extends StatelessWidget {
  const LecturerHistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lecturer History')),
      body: const Center(child: Text('Lecturer History Page')),
    );
  }
}
