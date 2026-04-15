import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _answerController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _securityQuestion;
  int _currentStep = 0;
  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);
  static const Color brown = Color(0xFF8B6B4A);

  @override
  void dispose() {
    _emailController.dispose();
    _answerController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _getSecurityQuestion() async {
    if (!_validateEmail()) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final response = await ApiService.getUserSecurityQuestion(
        _emailController.text.trim(),
      );

      if (response['has_security_question'] &&
          response['security_question_text'] != null) {
        setState(() {
          _securityQuestion = response['security_question_text'];
          _currentStep = 1;
          _isSuccess = true;
          _message = '';
        });
      } else {
        setState(() {
          _isSuccess = false;
          _message =
              'Este usuario no tiene pregunta de seguridad configurada.\n\nPor favor, contacta al administrador o intenta con otro método de recuperación.';
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _message = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyAnswer() async {
    if (_answerController.text.isEmpty) {
      setState(() => _message = 'Ingresa tu respuesta');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await ApiService.verifySecurityAnswer(
        email: _emailController.text.trim(),
        securityAnswer: _answerController.text,
      );

      setState(() {
        _currentStep = 2;
        _isSuccess = true;
        _message = 'Respuesta verificada correctamente';
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _message = '');
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _message = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_newPasswordController.text.length < 6) {
      setState(() => _message = 'La contraseña debe tener al menos 6 caracteres');
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _message = 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await ApiService.resetPasswordWithSecurity(
        email: _emailController.text.trim(),
        securityAnswer: _answerController.text,
        newPassword: _newPasswordController.text,
      );

      setState(() {
        _isSuccess = true;
        _message = '✅ Contraseña actualizada exitosamente';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _message = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  bool _validateEmail() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _message = 'Por favor ingresa tu email');
      return false;
    }
    if (!email.contains('@')) {
      setState(() => _message = 'Email inválido');
      return false;
    }
    return true;
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _message = '';
        if (_currentStep == 0) {
          _answerController.clear();
        } else if (_currentStep == 1) {
          _newPasswordController.clear();
          _confirmPasswordController.clear();
        }
      });
    }
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hintColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.75) ?? Colors.grey;
    final labelColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.85) ?? Colors.grey;

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: labelColor),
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

  Widget _buildStepIndicator(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildStepItem(context, 0, 'Correo')),
        _buildStepLine(context, _currentStep >= 1),
        Expanded(child: _buildStepItem(context, 1, 'Pregunta')),
        _buildStepLine(context, _currentStep >= 2),
        Expanded(child: _buildStepItem(context, 2, 'Clave')),
      ],
    );
  }

  Widget _buildStepItem(BuildContext context, int step, String label) {
    final theme = Theme.of(context);
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? primaryGreen : theme.dividerColor,
            border: isCurrent ? Border.all(color: darkGreen, width: 2.2) : null,
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: primaryGreen.withOpacity(0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : softColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isCurrent ? primaryGreen : softColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(BuildContext context, bool isActive) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFA8CFA0) : theme.dividerColor,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildMessageBox(BuildContext context) {
    if (_message.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isSuccess
            ? (isDark ? const Color(0xFF16261A) : const Color(0xFFF1FAF3))
            : (isDark ? const Color(0xFF2A1818) : const Color(0xFFFFF1F1)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isSuccess
              ? (isDark ? const Color(0xFF2D5A35) : const Color(0xFFB6DEC0))
              : (isDark ? const Color(0xFF5A2A2A) : const Color(0xFFF0C5C5)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: _isSuccess ? primaryGreen : Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _message,
              style: TextStyle(
                color: _isSuccess
                    ? (isDark ? const Color(0xFF98D6A4) : darkGreen)
                    : (isDark
                        ? const Color(0xFFFF8A80)
                        : const Color(0xFFB54747)),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailStep(BuildContext context) {
    return TextFormField(
      controller: _emailController,
      decoration: _inputDecoration(
        context,
        label: 'Correo electrónico',
        hint: 'correo@email.com',
        prefixIcon: Icons.email_outlined,
      ),
      keyboardType: TextInputType.emailAddress,
      onChanged: (_) => setState(() => _message = ''),
    );
  }

  Widget _buildQuestionStep(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B2A1F) : const Color(0xFFF7FBF7),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? const Color(0xFF2E4A35) : const Color(0xFFD8E8DA),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.help_outline_rounded, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Tu pregunta de seguridad',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _securityQuestion ?? 'Cargando...',
                style: TextStyle(
                  fontSize: 15,
                  color: titleColor,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _answerController,
          decoration: _inputDecoration(
            context,
            label: 'Tu respuesta',
            hint: 'Ingresa la respuesta exactamente como la registraste',
            prefixIcon: Icons.security_outlined,
          ),
          onChanged: (_) => setState(() => _message = ''),
          onFieldSubmitted: (_) => _verifyAnswer(),
        ),
      ],
    );
  }

  Widget _buildPasswordStep(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Column(
      children: [
        TextFormField(
          controller: _newPasswordController,
          decoration: _inputDecoration(
            context,
            label: 'Nueva contraseña',
            hint: 'Mínimo 6 caracteres',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNewPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: softColor,
              ),
              onPressed: () {
                setState(() => _obscureNewPassword = !_obscureNewPassword);
              },
            ),
          ),
          obscureText: _obscureNewPassword,
          onChanged: (_) => setState(() => _message = ''),
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: _confirmPasswordController,
          decoration: _inputDecoration(
            context,
            label: 'Confirmar contraseña',
            hint: 'Vuelve a escribir la contraseña',
            prefixIcon: Icons.lock_reset_outlined,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: softColor,
              ),
              onPressed: () {
                setState(() =>
                    _obscureConfirmPassword = !_obscureConfirmPassword);
              },
            ),
          ),
          obscureText: _obscureConfirmPassword,
          onChanged: (_) => setState(() => _message = ''),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF23201D) : const Color(0xFFF8F7F4),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? const Color(0xFF3A3530) : const Color(0xFFE7E0D6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: brown),
                  const SizedBox(width: 8),
                  Text(
                    'Recomendaciones de seguridad',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '• Usa al menos 6 caracteres\n'
                '• Combina letras y números\n'
                '• Evita contraseñas comunes\n'
                '• No uses información personal',
                style: TextStyle(
                  color: softColor,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStepContent(BuildContext context) {
    if (_currentStep == 0) return _buildEmailStep(context);
    if (_currentStep == 1) return _buildQuestionStep(context);
    return _buildPasswordStep(context);
  }

  String _stepTitle() {
    if (_currentStep == 0) return '¿Olvidaste tu contraseña?';
    if (_currentStep == 1) return 'Pregunta de seguridad';
    return 'Nueva contraseña';
  }

  String _stepDescription() {
    if (_currentStep == 0) {
      return 'Ingresa tu correo para verificar tu identidad.';
    }
    if (_currentStep == 1) {
      return 'Responde correctamente tu pregunta de seguridad.';
    }
    return 'Crea una nueva contraseña para recuperar el acceso.';
  }

  IconData _stepIcon() {
    if (_currentStep == 0) return Icons.mark_email_read_outlined;
    if (_currentStep == 1) return Icons.verified_user_outlined;
    return Icons.lock_reset_outlined;
  }

  String _buttonText() {
    if (_currentStep == 0) return 'Continuar';
    if (_currentStep == 1) return 'Verificar respuesta';
    return 'Restablecer contraseña';
  }

  VoidCallback _handlePrimaryAction() {
    return () {
      if (_currentStep == 0) {
        _getSecurityQuestion();
      } else if (_currentStep == 1) {
        _verifyAnswer();
      } else {
        _resetPassword();
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Recuperar contraseña',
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
          onPressed: () {
            if (_currentStep > 0) {
              _goBack();
            } else {
              Navigator.pop(context);
            }
          },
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.24),
                          width: 1.2,
                        ),
                      ),
                      child: Icon(_stepIcon(), color: Colors.white, size: 34),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _stepTitle(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _stepDescription(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 14,
                        height: 1.4,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStepIndicator(context),
                    const SizedBox(height: 24),
                    _buildCurrentStepContent(context),
                    _buildMessageBox(context),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        if (_currentStep > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : _goBack,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(color: theme.dividerColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                'Atrás',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),
                        if (_currentStep > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handlePrimaryAction(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              disabledBackgroundColor:
                                  colorScheme.primary.withOpacity(0.6),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isLoading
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
                                : Text(
                                    _buttonText(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  '← Volver al inicio de sesión',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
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