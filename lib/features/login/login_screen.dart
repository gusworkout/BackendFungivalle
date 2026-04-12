import 'package:flutter/material.dart';
import 'widgets/login_header.dart';
import 'widgets/login_form.dart';
import 'widgets/social_buttons.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: const [
            LoginHeader(),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  LoginForm(),
                  SocialButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
