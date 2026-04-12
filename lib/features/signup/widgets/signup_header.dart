import 'package:flutter/material.dart';

class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            const Text(
              'CREAR CUENTA',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
        const SizedBox(height: 20),

        /// Icono circular
        Container(
          height: 90,
          width: 90,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.25),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.park,
            size: 42,
            color: Colors.green,
          ),
        ),
      ],
    );
  }
}
