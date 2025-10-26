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
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
