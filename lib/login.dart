import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // For SocketException
import 'dart:async'; // For TimeoutException
import 'register.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Destination pages
import 'student/student_main_navigation.dart';
import 'lecturer/lecturer_main_navigation.dart';
import 'staff/staff_main_navigation.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  String _baseUrl = '';

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
  }

  // --- Set backend IP ---
  void _setBaseUrl() {
    String? hostIp = dotenv.env['HOST_IP'];
    _baseUrl = 'http://$hostIp:3000/api';
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final String apiUrl = "$_baseUrl/auth/login";
    final body = json.encode({
      'username': usernameController.text.trim(),
      'password': passwordController.text.trim(),
    });

    try {
      debugPrint('Login: POST $apiUrl');
      debugPrint('Login: request body: $body');

      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      setState(() => isLoading = false);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String role = data['role'];
        final int userId = data['id'];
        final String username = data['username'];
        // ✅ FIX 1: Get the email from the login response
        final String email = data['email'] ?? '';

        if (!mounted) return;

        // Navigate to correct role page
        if (role == 'student') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => StudentMainNavigation(
                userId: userId,
                username: username,
                email: email, // ✅ FIX 2: Pass the email
              ),
            ),
          );
        } else if (role == 'lecturer') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LecturerMainNavigation(
                userId: userId,
                username: username,
                email: email, // ✅ FIX 3: Pass the email
              ),
            ),
          );
        } else if (role == 'staff') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => StaffMainNavigation(
                userId: userId,
                username: username,
                email: email, // ✅ FIX 4: Pass the email
              ),
            ),
          );
        } else {
          setState(() {
            errorMessage = "Login successful but role '$role' not recognized.";
          });
        }
      } else {
        debugPrint('Login: server responded ${response.statusCode}');
        debugPrint('Login: response body: ${response.body}');
        final data = json.decode(response.body);
        setState(() {
          errorMessage = data['error'] ?? "Invalid username or password.";
        });
      }
    } on TimeoutException catch (_) {
      setState(() {
        isLoading = false;
        errorMessage = 'Connection timed out. Check if the backend is running.';
      });
    } on SocketException catch (_) {
      setState(() {
        isLoading = false;
        errorMessage =
            'Cannot connect to server. Make sure you’re on the same Wi-Fi as ${dotenv.env['HOST_IP']}.';
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Unexpected error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5F8B8B),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.meeting_room,
                  size: 80,
                  color: Color(0xFF2B6C6C),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Room Reservation',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2B6C6C),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Login',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildInputField(
                        controller: usernameController,
                        label: "Username",
                        icon: Icons.person_outline,
                        validator: (value) => value!.isEmpty
                            ? "Please enter your username"
                            : null,
                      ),
                      const SizedBox(height: 15),
                      _buildInputField(
                        controller: passwordController,
                        label: "Password",
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: (value) => value!.isEmpty
                            ? "Please enter your password"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      if (errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5F8B8B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Text(
                                  "Login",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don’t have an account? "),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Register(),
                                ),
                              );
                            },
                            child: const Text(
                              "Register",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black54),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
      ),
    );
  }
}
