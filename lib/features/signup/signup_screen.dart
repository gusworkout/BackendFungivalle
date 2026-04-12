import 'package:flutter/material.dart';
import 'widgets/signup_form.dart';
import 'widgets/signup_header.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 231, 142, 94),
              Color.fromARGB(255, 241, 194, 162),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: const [
                SignUpHeader(),
                SignUpForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
