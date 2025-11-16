import 'package:flutter/material.dart';
import 'login.dart'; // Your login page
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // For .env file
import 'package:shared_preferences/shared_preferences.dart';

class Account extends StatefulWidget {
  final int userId;
  final String username;
  final String email;
  final String role;

  const Account({
    super.key,
    required this.userId,
    required this.username,
    required this.email,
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

  // Controllers for the add lecturer dialog
  final TextEditingController _lecturerUser = TextEditingController();
  final TextEditingController _lecturerEmail = TextEditingController();
  final TextEditingController _lecturerPass = TextEditingController();
  final TextEditingController _lecturerConfirmPass = TextEditingController();

  late String _baseUrl;

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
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

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null) {
      debugPrint("Auth Token not found!");
      return {};
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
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
                // Clear token on logout
                SharedPreferences.getInstance().then((prefs) {
                  prefs.remove('token');
                });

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

  /// Shows the dialog box for changing the password.
  void _showChangePasswordDialog() {
    // Clear any old text from controllers
    _oldPass.clear();
    _newPass.clear();
    _confirmPass.clear();

    // Variable to hold the error message, scoped to the dialog
    String? dialogError;

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Use StatefulBuilder to allow the dialog to update its own state
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Change Password"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _oldPass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Old Password",
                    ),
                  ),
                  TextField(
                    controller: _newPass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "New Password",
                    ),
                  ),
                  TextField(
                    controller: _confirmPass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Confirm Password",
                    ),
                  ),
                  // ===================================
                  // ✅ NEW ERROR MESSAGE WIDGET
                  // ===================================
                  if (dialogError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        dialogError!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                      ),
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
                  // Make onPressed async to handle API call
                  onPressed: () async {
                    // --- 1. Validation ---
                    if (_newPass.text != _confirmPass.text) {
                      setDialogState(() {
                        dialogError = "New passwords do not match";
                      });
                      return;
                    }
                    if (_oldPass.text.isEmpty || _newPass.text.isEmpty) {
                      setDialogState(() {
                        dialogError = "Fields cannot be empty";
                      });
                      return;
                    }

                    // --- 2. API Call Logic (from _handleChangePassword) ---
                    final messenger = ScaffoldMessenger.of(context);
                    final mainNavigator = Navigator.of(context);
                    final String apiUrl = "$_baseUrl/user/password";

                    final headers = await _getAuthHeaders();
                    if (headers.isEmpty) {
                      setDialogState(() {
                        dialogError = "Error 401: Not logged in.";
                      });
                      return;
                    }

                    try {
                      final response = await http.put(
                        Uri.parse(apiUrl),
                        headers: headers,
                        body: json.encode({
                          'oldPassword': _oldPass.text,
                          'newPassword': _newPass.text,
                        }),
                      );

                      if (response.statusCode == 200) {
                        // --- Success ---
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove('token');

                        Navigator.pop(dialogContext); // Close the dialog
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Password updated. Please log in again.",
                            ),
                          ),
                        );
                        mainNavigator.pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LogoutPage(),
                          ),
                          (Route<dynamic> route) => false,
                        );
                      } else {
                        // --- Failure ---
                        final error = json.decode(response.body)['error'];
                        setDialogState(() {
                          dialogError = error ?? "An unknown error occurred";
                        });
                      }
                    } catch (e) {
                      setDialogState(() {
                        dialogError = "Failed to connect to server.";
                      });
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Handles the API call to add a new lecturer.
  Future<void> _handleAddLecturer(BuildContext dialogContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final dialogNavigator = Navigator.of(dialogContext);
    final String apiUrl = "$_baseUrl/lecturers";

    final headers = await _getAuthHeaders();
    if (headers.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Error 401: You are not logged in.")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: json.encode({
          'username': _lecturerUser.text,
          'email': _lecturerEmail.text,
          'password': _lecturerPass.text,
          'confirmPassword': _lecturerConfirmPass.text,
        }),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 201) {
        dialogNavigator.pop();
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

  /// Shows the dialog to add a new lecturer.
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
          if (widget.role.toLowerCase() != 'lecturer')
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: _showChangePasswordDialog,
              tooltip: "Change Password",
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
              if (widget.role.toLowerCase() != "staff")
                const SizedBox(height: 40),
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
