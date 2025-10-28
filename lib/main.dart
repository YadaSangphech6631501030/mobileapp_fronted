// import 'package:flutter/material.dart';


// void main() {
//   runApp(MaterialApp(debugShowCheckedModeBanner: false, home:);
// }
import 'package:flutter/material.dart';
import 'package:mobileapp_project/register.dart';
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

      },
    );
  }
}
