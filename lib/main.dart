// import 'package:flutter/material.dart';


// void main() {
//   runApp(MaterialApp(debugShowCheckedModeBanner: false, home:);
// }
import 'package:flutter/material.dart';
import 'account.dart'; // <- อย่าลืมเปลี่ยนชื่อไฟล์ให้ตรงกับไฟล์ที่คุณบันทึกไว้

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // เอาแถบ Debug ออก
      title: 'Account Page Demo',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        fontFamily: 'Arial',
      ),
      home: const AccountPage(username: 'Name'), // ส่งชื่อไปแสดงในหน้า Account
    );
  }
}
