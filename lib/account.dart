import 'package:flutter/material.dart';
import 'login.dart'; // Added import for your Login page

// 1. Changed Account to extend StatefulWidget
class Account extends StatefulWidget {
  final String username;

  const Account({super.key, required this.username});

  @override
  // 2. Create the State class
  State<Account> createState() => _AccountState();
}

// 3. Created the _AccountState class
class _AccountState extends State<Account> {
  // 4. Moved the _showLogoutDialog method into the State class
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.pop(context); // Just close the dialog
              },
            ),
            TextButton(
              // <-- CHANGED
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF587A7A), // Standard Accent
              ),
              child: const Text('Confirm'),
              onPressed: () {
                // Close the dialog first, then navigate
                // Navigator.pop(context); // This happens implicitly with pushAndRemoveUntil
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LogoutPage()),
                  (Route<dynamic> route) => false, // Remove all previous routes
                );
              },
            ),
          ],
        );
      },
    );
  }

  // 5. Moved the build method into the State class
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // <-- CHANGED
      // --- BottomNavigationBar REMOVED ---
      body: Column(
        children: [
          // Header bar
          Container(
            width: double.infinity,
            color: const Color(
              0xFFB2DFDB,
            ), // <-- CHANGED (was Colors.teal[200])
            // Add SafeArea padding to the top
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16.0,
              left: 16.0,
              right: 16.0,
              bottom: 16.0,
            ),
            child: const Text(
              'Account',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),

          const SizedBox(height: 40),

          // Profile Icon
          const CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFFB2DFDB), // Standard Primary
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),

          const SizedBox(height: 10),

          // Username text
          // 6. Accessed username via `widget.username`
          Text(
            widget.username,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 40),

          // Logout Button
          ElevatedButton(
            onPressed: () {
              // Call the method now part of the State class
              _showLogoutDialog(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(
                0xFF587A7A,
              ), // <-- CHANGED (Standard Accent)
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// Example LogoutPage (remains the same)
// This should be in its own file or imported, but is here for compilation.
class LogoutPage extends StatelessWidget {
  const LogoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'You have been logged out.',
              style: TextStyle(
                fontSize: 20,
                color: const Color(0xFF587A7A), // <-- CHANGED
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF587A7A), // <-- CHANGED
              ),
              onPressed: () {
                // Navigate back to the Login Screen and remove all routes behind it
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Login(),
                  ), // Navigate to Login page
                  (Route<dynamic> route) => false,
                );
              },
              child: const Text(
                'Back to Login',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
