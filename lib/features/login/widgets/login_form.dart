import 'package:flutter/material.dart';
import '../../signup/signup_screen.dart';
import '../../home/home_screen.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bienvenido de vuelta a\nFungiValle',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Identifica las especies de hongos locales.',
          style: TextStyle(color: Colors.green),
        ),
        const SizedBox(height: 24),

        /// Email
        const Text('Correo'),
        const SizedBox(height: 6),
        TextFormField(decoration: _inputDecoration('correo@email.com')),
        const SizedBox(height: 16),

        /// Password
        const Text('Contraseña'),
        const SizedBox(height: 6),
        TextFormField(
          obscureText: _obscurePassword,
          decoration: _inputDecoration(
            'Ingresa tu contraseña',
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
        ),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: const Text('Olvidó su contraseña?'),
          ),
        ),

        const SizedBox(height: 8),

        /// Login Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.greenAccent.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomeScreen(),
                ),
              );
            },
            child: const Text(
              'Iniciar sesión',
              style: TextStyle(fontSize: 18, color: Colors.black),
            ),
          ),
        ),

        const SizedBox(height: 16),

        Center(
          child: TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SignUpScreen()),
              );
            },
            child: const Text('¿Eres nuevo? Crea una cuenta'),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
