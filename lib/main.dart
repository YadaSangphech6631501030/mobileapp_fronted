import 'package:flutter/material.dart';
import 'login.dart';
import 'student/student_main_navigation.dart';
import 'staff/staff_main_navigation.dart';
import 'lecturer/lecturer_main_navigation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MobileApp Project',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF95C6C9)),
        useMaterial3: true,
      ),
      home: const Login(),
    );
  }
}
