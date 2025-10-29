// Login page
// User have to input  usernaeme or email and password for login
// Add some error message in case that user input wrong information
// Add text button for link to register page
// Make condition for login by user role
//  role student -> student_browse_room_lists
//  role lecturer -> lecturer_dashboard
//  role staff -> staff_dashboard

import 'package:flutter/material.dart';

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

  // จำลองข้อมูลผู้ใช้
  final List<Map<String, String>> users = [
    {'username': 'toon', 'password': '1234', 'role': 'student'},
    {'username': 'lecturerJohn', 'password': 'abcd', 'role': 'lecturer'},
    {'username': 'adminStaff', 'password': 'admin', 'role': 'staff'},
  ];

  void login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 1)); 

    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    final user = users.firstWhere(
      (u) => u['username'] == username && u['password'] == password,
      orElse: () => {},
    );

    setState(() => isLoading = false);

    if (user.isNotEmpty) {
      setState(() => errorMessage = null);

      if (user['role'] == 'student') {
        Navigator.pushReplacementNamed(context, '/student_browse_room_lists');
      } else if (user['role'] == 'lecturer') {
        Navigator.pushReplacementNamed(context, '/lecturer_dashboard');
      } else if (user['role'] == 'staff') {
        Navigator.pushReplacementNamed(context, '/staff_dashboard');
      }
    } else {
      setState(() => errorMessage = "Incorrect username or password.");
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
                const Icon(Icons.meeting_room, size: 80, color: Color(0xFF2B6C6C)),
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
                  'Login',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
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
                        validator: (value) =>
                            value!.isEmpty ? "Please enter your username" : null,
                      ),
                      const SizedBox(height: 15),
                      _buildInputField(
                        controller: passwordController,
                        label: "Password",
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: (value) =>
                            value!.isEmpty ? "Please enter your password" : null,
                      ),
                      const SizedBox(height: 10),
                      if (errorMessage != null)
                        Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 25),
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
                              ? const CircularProgressIndicator(color: Colors.white)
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
                              Navigator.pushNamed(context, '/register');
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }
}