// import 'package:flutter/material.dart';


// void main() {
//   runApp(MaterialApp(debugShowCheckedModeBanner: false, home:);
// }
import 'package:flutter/material.dart';
import 'account.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const AccountPage(username: 'John Doe'),
              ),
            );
          },
          child: const Text("Login"),
        ),
      ),
    );
  }
}
