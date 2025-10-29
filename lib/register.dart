import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // For SocketException
import 'dart:async'; // For TimeoutException
import 'package:flutter/foundation.dart'; // For kDebugMode
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  // --- Style Fix: Use dynamic _baseUrl like login.dart ---
  String _baseUrl = '';

  @override
  void initState() {
    super.initState();
    _setBaseUrl();
  }

  // --- Style Fix: Added _setBaseUrl, copied from login.dart ---
  void _setBaseUrl() {
    // --- USE YOUR COMPUTER'S WI-FI IP HERE ---
    String? hostIp = dotenv.env['HOST_IP']; // <-- Your IP
    _baseUrl = 'http://$hostIp:3000/api';
    if (kDebugMode) {
      debugPrint('API Base URL set to: $_baseUrl');
    }
  }

  @override
  void dispose() {
    // Clean up the controllers when the widget is disposed.
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  /// Shows a customized SnackBar message.
  void _showSnackBar(String message, {bool isError = false}) {
    // Check if the widget is still in the tree.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  void registerUser() async {
    // 1. Validate the form
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    // --- URL Fix: Build URL from _baseUrl ---
    // This now correctly points to: http://192.168.1.103:3000/api/auth/register
    final String apiUrl = "$_baseUrl/auth/register";

    try {
      // 2. Prepare the data to send
      final body = jsonEncode({
        'username': usernameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
        'confirmPassword': confirmPasswordController.text.trim(),
        'role': 'student', // Default role on registration
      });

      // --- Style Fix: Added debug logging like login.dart ---
      if (kDebugMode) {
        debugPrint('Register: POST $apiUrl');
        debugPrint('Register: request body: $body');
      }

      // 3. Send the POST request to the API
      final response = await http
          .post(
            // --- URL Fix: Use the new apiUrl variable ---
            Uri.parse(apiUrl),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: body,
          )
          .timeout(const Duration(seconds: 10)); // 10-second timeout

      // 4. Handle the response
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // SUCCESS (Created)
        _showSnackBar("Register successful! Please log in.");
        if (mounted) {
          Navigator.pop(context); // Bring user back to login page
        }
      } else {
        // ERROR (400, 409, 500, etc.)
        // --- Style Fix: Added debug logging like login.dart ---
        if (kDebugMode) {
          debugPrint('Register: server responded ${response.statusCode}');
          debugPrint('Register: response body: ${response.body}');
        }
        // Show the error message from the API
        String errorMessage = responseBody['error'] ?? 'Registration failed.';
        _showSnackBar(errorMessage, isError: true);
      }
      // --- Style Fix: Added specific exceptions like login.dart ---
    } on TimeoutException catch (_) {
      _showSnackBar(
        'Connection timed out. Check if the backend is running.',
        isError: true,
      );
    } on SocketException catch (_) {
      _showSnackBar(
        'Cannot connect to server. Check your Wi-Fi and IP address.',
        isError: true,
      );
    } catch (e) {
      // 5. Handle network or other exceptions
      if (kDebugMode) {
        print("Registration Error: $e");
      }
      _showSnackBar('An unexpected error occurred: $e', isError: true);
    } finally {
      // 6. Stop the loading indicator
      if (mounted) {
        setState(() => isLoading = false);
      }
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
                const SizedBox(height: 20),
                const Icon(
                  Icons.meeting_room,
                  size: 80,
                  color: Color(0xFF2B6C6C),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Room reservation',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2B6C6C),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Register',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildInputField(
                        controller: usernameController,
                        label: "UserName",
                        icon: Icons.person_outline,
                        validator: (value) => value!.isEmpty
                            ? "Please enter your username"
                            : null,
                      ),
                      const SizedBox(height: 15),
                      _buildInputField(
                        controller: emailController,
                        label: "Email",
                        icon: Icons.email_outlined,
                        validator: (value) {
                          if (value!.isEmpty) return "Please enter your email";
                          // Simple email validation
                          if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                            return "Please enter a valid email";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildInputField(
                        controller: passwordController,
                        label: "Password",
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return "Please enter your password";
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildInputField(
                        controller: confirmPasswordController,
                        label: "Confirm Password",
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: (value) {
                          if (value!.isEmpty) return "Please confirm password";
                          if (value != passwordController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : registerUser,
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
                                  "Register",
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
                          const Text("Already have accounts? "),
                          GestureDetector(
                            onTap: () {
                              // Navigate back to login page
                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Log in",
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
      // Automatically validate as the user types, after the first submission attempt
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
