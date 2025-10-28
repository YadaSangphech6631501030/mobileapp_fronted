import 'package:flutter/material.dart';
import 'login.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const Login(),
        '/register': (context) => const Register(), // หน้า register ที่จะสร้างต่อ
        '/student_browse_room_lists': (context) => const StudentBrowseRoom(),
        '/lecturer_dashboard': (context) => const LecturerDashboard(),
        '/staff_dashboard': (context) => const StaffDashboard(),
      },
    );
  }
}
