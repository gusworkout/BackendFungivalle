import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'explore_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _securityAnswerController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  bool _includeSecurityQuestion = false;
  int? _selectedQuestionId;
  String? _selectedQuestionText;
  List<Map<String, dynamic>> _securityQuestions = [];
  bool _loadingQuestions = false;

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);

  List<Map<String, dynamic>> get _fallbackQuestions => const [
        {
          'id': 1,
          'question_text': '¿Cuál es el nombre de tu mascota favorita?',
        },
        {
          'id': 2,
          'question_text': '¿Cuál es el apellido de soltera de tu madre?',
        },
        {
          'id': 3,
          'question_text': '¿En qué ciudad naciste?',
        },
        {
          'id': 4,
          'question_text': '¿Cuál es el nombre de tu primer colegio?',
        },
        {
          'id': 5,
          'question_text':
              '¿Cuál es el nombre de tu mejor amigo/a de la infancia?',
        },
      ];

  @override
  void initState() {
    super.initState();
    _loadSecurityQuestions();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _securityAnswerController.dispose();
    super.dispose();
  }

  Future<void> _loadSecurityQuestions() async {
    setState(() => _loadingQuestions = true);

    try {
      final response = await http.get(
        Uri.parse('http://10.224.12.20:8000/security/questions'),
        //Uri.parse('http://10.67.2.183:8000/security/questions'),//Pruebas
      );

      List<Map<String, dynamic>> parsedQuestions = [];

      if (response.statusCode == 200) {
        final dynamic data = jsonDecode(response.body);

        dynamic rawQuestions;

        if (data is Map<String, dynamic>) {
          if (data['questions'] is List) {
            rawQuestions = data['questions'];
          } else if (data['data'] is List) {
            rawQuestions = data['data'];
          } else if (data['results'] is List) {
            rawQuestions = data['results'];
          }
        } else if (data is List) {
          rawQuestions = data;
        }

        if (rawQuestions is List) {
          parsedQuestions = rawQuestions
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .where((item) =>
                  item['id'] != null && item['question_text'] != null)
              .toList();
        }
      }

      if (parsedQuestions.isEmpty) {
        parsedQuestions = List<Map<String, dynamic>>.from(_fallbackQuestions);
      }

      if (!mounted) return;
      setState(() {
        _securityQuestions = parsedQuestions;
      });
    } catch (e) {
      print('Error cargando preguntas: $e');

      if (!mounted) return;
      setState(() {
        _securityQuestions = List<Map<String, dynamic>>.from(_fallbackQuestions);
      });
    } finally {
      if (!mounted) return;
      setState(() => _loadingQuestions = false);
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes aceptar los términos y condiciones'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_includeSecurityQuestion &&
        (_selectedQuestionId == null ||
            _securityAnswerController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete la pregunta de seguridad'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.register(
      email: _emailController.text.trim(),
      fullName: _fullNameController.text.trim(),
      password: _passwordController.text,
      securityQuestionId: _includeSecurityQuestion ? _selectedQuestionId : null,
      securityAnswer:
          _includeSecurityQuestion ? _securityAnswerController.text : null,
    );

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ExploreScreen()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Cuenta creada exitosamente!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hintColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.75) ?? Colors.grey;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: hintColor, fontSize: 14),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: colorScheme.primary.withOpacity(0.9))
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: theme.inputDecorationTheme.fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _buildErrorBox(BuildContext context, String message) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A1818) : const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF5A2A2A) : const Color(0xFFF0C5C5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFFF8A80) : const Color(0xFFB54747),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityQuestionSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2A1F) : const Color(0xFFF5FAF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2E4A35) : const Color(0xFFD5E7D8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.security_outlined, color: colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pregunta de seguridad',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                    fontSize: 16,
                  ),
                ),
              ),
              Switch(
                value: _includeSecurityQuestion,
                onChanged: (value) {
                  setState(() {
                    _includeSecurityQuestion = value;
                    if (!value) {
                      _selectedQuestionId = null;
                      _selectedQuestionText = null;
                      _securityAnswerController.clear();
                    }
                  });
                },
                activeColor: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Es opcional, pero te ayudará a recuperar tu cuenta si olvidas la contraseña.',
            style: TextStyle(color: softColor, fontSize: 13, height: 1.4),
          ),
          if (_includeSecurityQuestion) ...[
            const SizedBox(height: 16),
            Divider(color: theme.dividerColor),
            const SizedBox(height: 12),
            Text(
              'Selecciona una pregunta',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            _loadingQuestions
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(color: colorScheme.primary),
                    ),
                  )
                : DropdownButtonFormField<int>(
                    isExpanded: true,
                    menuMaxHeight: 300,
                    value: _selectedQuestionId,
                    dropdownColor: theme.cardColor,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.inputDecorationTheme.fillColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            BorderSide(color: colorScheme.primary, width: 1.5),
                      ),
                    ),
                    items: _securityQuestions.map((question) {
                      return DropdownMenuItem<int>(
                        value: question['id'] as int,
                        child: SizedBox(
                          width: double.infinity,
                          child: Text(
                            question['question_text'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: titleColor,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedQuestionId = value;
                        if (value != null) {
                          _selectedQuestionText = _securityQuestions
                              .firstWhere((q) => q['id'] == value)['question_text']
                              .toString();
                        }
                      });
                    },
                    validator: (value) {
                      if (_includeSecurityQuestion && value == null) {
                        return 'Seleccione una pregunta';
                      }
                      return null;
                    },
                    hint: Text(
                      'Elige una pregunta',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: softColor),
                    ),
                    iconEnabledColor: softColor,
                  ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _securityAnswerController,
              decoration: _inputDecoration(
                context,
                hint: 'Tu respuesta a la pregunta',
                prefixIcon: Icons.edit_outlined,
              ),
              validator: (value) {
                if (_includeSecurityQuestion &&
                    (value == null || value.isEmpty)) {
                  return 'Ingrese una respuesta';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Text(
              'Guarda esta respuesta tal como la recuerdes. La necesitarás para recuperar tu contraseña.',
              style: TextStyle(
                fontSize: 12,
                color: softColor,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Crear cuenta',
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor ?? titleColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: theme.appBarTheme.foregroundColor ?? titleColor,
          ),
          onPressed: _goToLogin,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(context).padding.bottom + 24,
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 26,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primaryGreen, darkGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: primaryGreen.withOpacity(0.20),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      height: 74,
                      width: 74,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                          width: 1.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Únete a FungiValle',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crea tu cuenta para documentar e identificar especies de hongos en Valledupar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _goToLogin,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Volver al login'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.45)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.20)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Completa tu registro',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ingresa tus datos para crear una cuenta nueva.',
                        style: TextStyle(
                          fontSize: 14,
                          color: softColor,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Nombre completo',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _fullNameController,
                        decoration: _inputDecoration(
                          context,
                          hint: 'Ingresa tu nombre completo',
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa tu nombre completo';
                          }
                          if (value.length < 3) {
                            return 'El nombre debe tener al menos 3 caracteres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Correo electrónico',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        decoration: _inputDecoration(
                          context,
                          hint: 'ejemplo@email.com',
                          prefixIcon: Icons.mail_outline_rounded,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa tu correo';
                          }
                          if (!value.contains('@')) {
                            return 'Correo inválido';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Contraseña',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: _inputDecoration(
                          context,
                          hint: 'Crear una contraseña',
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: softColor,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor crea una contraseña';
                          }
                          if (value.length < 6) {
                            return 'La contraseña debe tener al menos 6 caracteres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Confirmar contraseña',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: _inputDecoration(
                          context,
                          hint: 'Repite tu contraseña',
                          prefixIcon: Icons.lock_reset_outlined,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: softColor,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor confirma tu contraseña';
                          }
                          if (value != _passwordController.text) {
                            return 'Las contraseñas no coinciden';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      _buildSecurityQuestionSection(context),

                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF23201D)
                              : const Color(0xFFF8F7F4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF3A3530)
                                : const Color(0xFFE7E0D6),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: _acceptTerms,
                              onChanged: (value) {
                                setState(() {
                                  _acceptTerms = value ?? false;
                                });
                              },
                              activeColor: colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Acepto los ',
                                    style: TextStyle(
                                      color: softColor,
                                      height: 1.4,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Términos y condiciones',
                                        style: TextStyle(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const TextSpan(text: ' y '),
                                      TextSpan(
                                        text: 'Política de privacidad',
                                        style: TextStyle(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (authProvider.errorMessage != null) ...[
                        _buildErrorBox(context, authProvider.errorMessage!),
                        const SizedBox(height: 20),
                      ],

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              authProvider.isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            disabledBackgroundColor:
                                colorScheme.primary.withOpacity(0.6),
                            padding: const EdgeInsets.symmetric(vertical: 17),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: authProvider.isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Crear cuenta',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _goToLogin,
                child: RichText(
                  text: TextSpan(
                    text: '¿Ya tienes una cuenta? ',
                    style: TextStyle(color: softColor),
                    children: [
                      TextSpan(
                        text: 'Inicia sesión',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}