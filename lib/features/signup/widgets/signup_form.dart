import 'package:flutter/material.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),

        const Text(
          'Entra en el club Micologos!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Comienza a documentar especies de hongos en\nValledupar, Colombia.',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 24),

        _label('Nombre completo'),
        _input(
          'Ingresa tu nombre completo',
          icon: Icons.person,
        ),

        _label('Correo'),
        _input(
          'ejemplo@email.com',
          icon: Icons.email,
        ),

        _label('Contraseña'),
        _input(
          'Crear una contraseña',
          icon: Icons.lock,
          obscure: _obscurePassword,
          suffix: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
        ),

        _label('Confirmar contraseña'),
        _input(
          'Repite tu contraseña',
          icon: Icons.lock_outline,
          obscure: _obscureConfirm,
          suffix: IconButton(
            icon: Icon(
              _obscureConfirm
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() => _obscureConfirm = !_obscureConfirm);
            },
          ),
        ),

        const SizedBox(height: 12),

        /// Terms
        Row(
          children: [
            Checkbox(
              value: _acceptedTerms,
              onChanged: (value) {
                setState(() => _acceptedTerms = value ?? false);
              },
              activeColor: Colors.green,
            ),
            Expanded(
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(color: Colors.black87),
                  children: [
                    TextSpan(text: 'Acepto los '),
                    TextSpan(
                      text: 'Terminos y condiciones',
                      style: TextStyle(color: Colors.green),
                    ),
                    TextSpan(text: ' & '),
                    TextSpan(
                      text: 'Politica de privacidad.',
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// Botón crear cuenta
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _acceptedTerms ? () {} : null,
            style: ElevatedButton.styleFrom(
              backgroundColor:  Colors.greenAccent.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(
              Icons.person_add, color: Colors.black),
            label: const Text(
              'Crear cuenta',
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Ya tienes una cuenta? Inicia sesión',
              style: TextStyle(color: Colors.black87),
            ),
          ),
        ),

        const SizedBox(height: 12),

        const Center(
          child: Text(
            '📍 VALLEDUPAR, COLOMBIA',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 14),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _input(
    String hint, {
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextFormField(
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
