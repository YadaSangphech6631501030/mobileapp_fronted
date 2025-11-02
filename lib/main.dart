import 'package:flutter/material.dart';
import 'package:mobileapp_project/lecturer/lecturer_main_navigation.dart';
import 'package:mobileapp_project/login.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mobileapp_project/staff/staff_main_navigation.dart';
import 'package:mobileapp_project/student/student_main_navigation.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: StaffMainNavigation()));
}
