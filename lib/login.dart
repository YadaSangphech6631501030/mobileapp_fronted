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
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? errorMessage;

  // จำลองข้อมูลผู้ใช้ (ในระบบจริงจะใช้ฐานข้อมูล MySQL หรือ API)
  final List<Map<String, String>> users = [
    {'username': 'toon', 'password': '1234', 'role': 'student'},
    {'username': 'lecturerJohn', 'password': 'abcd', 'role': 'lecturer'},
    {'username': 'adminStaff', 'password': 'admin', 'role': 'staff'},
  ];

  void login() {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    final user = users.firstWhere(
      (u) => u['username'] == username && u['password'] == password,
      orElse: () => {},
    );

    if (user.isNotEmpty) {
      setState(() {
        errorMessage = null;
      });

      // ไปหน้าตาม role
      if (user['role'] == 'student') {
        Navigator.pushReplacementNamed(context, '/student_browse_room_lists');
      } else if (user['role'] == 'lecturer') {
        Navigator.pushReplacementNamed(context, '/lecturer_dashboard');
      } else if (user['role'] == 'staff') {
        Navigator.pushReplacementNamed(context, '/staff_dashboard');
      }
    } else {
      setState(() {
        errorMessage = "Incorrect username or password.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5D8A8B),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            width: 320,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.meeting_room, size: 80, color: Color(0xFF5D8A8B)),
                const SizedBox(height: 10),
                const Text(
                  "Room reservation",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Log in",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline),
                    labelText: "UserName",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.lock_outline),
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                if (errorMessage != null)
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D8A8B),
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: login,
                  child: const Text("Login"),
                ),
                const SizedBox(height: 15),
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
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
