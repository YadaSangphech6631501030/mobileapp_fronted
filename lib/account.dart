import 'package:flutter/material.dart';
import 'login.dart'; // Your login page
// import 'register.dart'; // No longer needed here
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // For .env file

class Account extends StatefulWidget {
  final int userId;
  final String username;
  final String email; // ✅ ADDED: Email is now required
  final String role;

  const Account({
    super.key,
    required this.userId,
    required this.username,
    required this.email, // ✅ ADDED
    required this.role,
  });

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  // Controllers for the change password dialog
  final TextEditingController _oldPass = TextEditingController();
  final TextEditingController _newPass = TextEditingController();
  final TextEditingController _confirmPass = TextEditingController();

  // ✅ ADDED: Controllers for the add lecturer dialog
  final TextEditingController _lecturerUser = TextEditingController();
  final TextEditingController _lecturerEmail = TextEditingController();
  final TextEditingController _lecturerPass = TextEditingController();
  final TextEditingController _lecturerConfirmPass = TextEditingController();

  late String _baseUrl;

  @override
  void initState() {
    super.initState();
    _setBaseUrl(); // Load the URL when the page is first built
  }

  /// Loads the HOST_IP from the .env file and sets the base URL.
  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    if (hostIp == null) {
      print("HOST_IP not found in .env file. Using fallback 10.0.2.2");
      _baseUrl = 'http://10.0.2.2:3000/api';
    } else {
      _baseUrl = 'http://$hostIp:3000/api';
    }
  }

  /// Shows the logout confirmation dialog.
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
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF587A7A),
              ),
              child: const Text('Confirm'),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LogoutPage()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  /// Handles the API call to change the user's password.
  Future<void> _handleChangePassword(BuildContext dialogContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final dialogNavigator = Navigator.of(dialogContext);
    final String apiUrl = "$_baseUrl/user/password";

    try {
      final response = await http.put(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': widget.userId,
          'oldPassword': _oldPass.text,
          'newPassword': _newPass.text,
        }),
      );

      if (response.statusCode == 200) {
        dialogNavigator.pop();
        messenger.showSnackBar(
          const SnackBar(content: Text("Password updated successfully")),
        );
        _oldPass.clear();
        _newPass.clear();
        _confirmPass.clear();
      } else {
        final error = json.decode(response.body)['error'];
        messenger.showSnackBar(
          SnackBar(content: Text(error ?? "An unknown error occurred")),
        );
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Failed to connect to server: $e")),
      );
    }
  }

  /// Shows the dialog box for changing the password.
  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Change Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _oldPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Old Password"),
            ),
            TextField(
              controller: _newPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
            ),
            TextField(
              controller: _confirmPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Confirm Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(dialogContext),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF587A7A),
            ),
            child: const Text("Save"),
            onPressed: () {
              if (_newPass.text != _confirmPass.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("New passwords do not match")),
                );
              } else if (_oldPass.text.isEmpty || _newPass.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Fields cannot be empty")),
                );
              } else {
                _handleChangePassword(dialogContext);
              }
            },
          ),
        ],
      ),
    );
  }

  // ✅ ADDED: Function to call the addLecturer backend
  Future<void> _handleAddLecturer(BuildContext dialogContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final dialogNavigator = Navigator.of(dialogContext);
    final String apiUrl = "$_baseUrl/lecturers"; // Endpoint from your router

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': _lecturerUser.text,
          'email': _lecturerEmail.text,
          'password': _lecturerPass.text,
          'confirmPassword': _lecturerConfirmPass.text,
        }),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 201) {
        dialogNavigator.pop(); // Close the dialog on success
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              "Lecturer '${responseBody['username']}' added successfully",
            ),
          ),
        );
        // Clear text fields
        _lecturerUser.clear();
        _lecturerEmail.clear();
        _lecturerPass.clear();
        _lecturerConfirmPass.clear();
      } else {
        // Show error from backend (e.g., "username or email already exists")
        messenger.showSnackBar(
          SnackBar(content: Text(responseBody['error'] ?? "An error occurred")),
        );
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Failed to connect to server: $e")),
      );
    }
  }

  // ✅ ADDED: Dialog to add a new lecturer
  void _showAddLecturerDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Add New Lecturer"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _lecturerUser,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: _lecturerEmail,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _lecturerPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            TextField(
              controller: _lecturerConfirmPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Confirm Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(dialogContext),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF587A7A),
            ),
            child: const Text("Save"),
            onPressed: () {
              // --- Validation ---
              if (_lecturerPass.text != _lecturerConfirmPass.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Passwords do not match")),
                );
              } else if (_lecturerUser.text.isEmpty ||
                  _lecturerEmail.text.isEmpty ||
                  _lecturerPass.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("All fields are required")),
                );
              } else {
                _handleAddLecturer(dialogContext);
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8F8),
      appBar: AppBar(
        title: const Text(
          'Account',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF95C6C9),
        automaticallyImplyLeading: false,
        actions: [
          // ✅ --- FIX IS HERE --- ✅
          // Show settings button for 'student' and 'staff', but NOT 'lecturer'
          if (widget.role.toLowerCase() == 'student' ||
              widget.role.toLowerCase() == 'staff')
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: _showChangePasswordDialog,
              tooltip: "Settings",
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color(0xFFB2DFDB),
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                widget.username,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.email,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // This button is ONLY for staff
              if (widget.role.toLowerCase() == "staff") ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF587A7A),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: _showAddLecturerDialog,
                  child: const Text(
                    "Add New Lecturer",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Add spacing even if the staff button isn't built
              if (widget.role.toLowerCase() != "staff")
                const SizedBox(height: 40),

              // --- Logout Button (visible to all) ---
              ElevatedButton(
                onPressed: () => _showLogoutDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF587A7A),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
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
              // Add some padding at the bottom
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// A simple page shown after logging out.
class LogoutPage extends StatelessWidget {
  const LogoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'You have been logged out.',
              style: TextStyle(fontSize: 20, color: Color(0xFF587A7A)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF587A7A),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Login()),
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
