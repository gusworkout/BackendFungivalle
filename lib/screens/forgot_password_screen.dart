import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Controladores
  final _emailController = TextEditingController();
  final _answerController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Variables de estado
  String? _securityQuestion;
  int _currentStep = 0; // 0: email, 1: pregunta, 2: nueva contraseña
  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // Método para obtener la pregunta de seguridad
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

      if (response['has_security_question'] && response['security_question_text'] != null) {
        setState(() {
          _securityQuestion = response['security_question_text'];
          _currentStep = 1;
          _isSuccess = true;
          _message = '';
        });
      } else {
        setState(() {
          _isSuccess = false;
          _message = 'Este usuario no tiene pregunta de seguridad configurada.\n\n'
                     'Por favor, contacta al administrador o intenta con otro método de recuperación.';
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

  // Método para verificar la respuesta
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
      
      // Limpiar mensaje después de 2 segundos
      Future.delayed(Duration(seconds: 2), () {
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

  // Método para restablecer la contraseña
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

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_message),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // Regresar después de 3 segundos
      Future.delayed(Duration(seconds: 3), () {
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

  // Validar email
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

  // Regresar al paso anterior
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

  // Widget para indicador de pasos
  Widget _buildStepIndicator() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepCircle(0, 'Email'),
          _buildStepLine(),
          _buildStepCircle(1, 'Pregunta'),
          _buildStepLine(),
          _buildStepCircle(2, 'Nueva Pass'),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, String label) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.green[700] : Colors.grey[300],
            border: isCurrent ? Border.all(color: Colors.green[900]!, width: 2) : null,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? Colors.green[700] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine() {
    return Expanded(
      child: Container(
        height: 2,
        color: Colors.grey[300],
        margin: EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recuperar Contraseña'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 0) {
              _goBack();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            
            // Indicador de pasos
            _buildStepIndicator(),
            
            // Icono según el paso
            Center(
              child: Icon(
                _currentStep == 0 ? Icons.email :
                _currentStep == 1 ? Icons.security :
                Icons.lock_reset,
                size: 80,
                color: Colors.green[700],
              ),
            ),
            SizedBox(height: 20),
            
            // Título según el paso
            Text(
              _currentStep == 0 ? '¿Olvidaste tu contraseña?' :
              _currentStep == 1 ? 'Pregunta de Seguridad' :
              'Nueva Contraseña',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            
            // Descripción según el paso
            Text(
              _currentStep == 0 ? 'Ingresa tu email para verificar tu identidad.' :
              _currentStep == 1 ? 'Responde la siguiente pregunta de seguridad.' :
              'Crea una nueva contraseña para tu cuenta.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 40),
            
            // Paso 1: Email
            if (_currentStep == 0) _buildEmailStep(),
            
            // Paso 2: Pregunta de seguridad
            if (_currentStep == 1) _buildQuestionStep(),
            
            // Paso 3: Nueva contraseña
            if (_currentStep == 2) _buildPasswordStep(),
            
            // Mensaje
            if (_message.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isSuccess ? Colors.green[50] : Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isSuccess ? Colors.green.shade200 : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isSuccess ? Icons.check_circle : Icons.error,
                      color: _isSuccess ? Colors.green : Colors.red,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _message,
                        style: TextStyle(
                          color: _isSuccess ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            
            // Botones de navegación
            SizedBox(height: 30),
            Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _goBack,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Atrás',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () {
                      if (_currentStep == 0) {
                        _getSecurityQuestion();
                      } else if (_currentStep == 1) {
                        _verifyAnswer();
                      } else {
                        _resetPassword();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            _currentStep == 0 ? 'Continuar' :
                            _currentStep == 1 ? 'Verificar Respuesta' :
                            'Restablecer Contraseña',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
            
            // Enlace para volver
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  '← Volver al inicio de sesión',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget para paso 1: Email
  Widget _buildEmailStep() {
    return Column(
      children: [
        TextFormField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => setState(() => _message = ''),
        ),
      ],
    );
  }

  // Widget para paso 2: Pregunta de seguridad
  Widget _buildQuestionStep() {
    return Column(
      children: [
        // Card con la pregunta
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu pregunta de seguridad:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  _securityQuestion ?? 'Cargando...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
        
        // Campo para respuesta
        TextFormField(
          controller: _answerController,
          decoration: InputDecoration(
            labelText: 'Tu respuesta',
            hintText: 'Ingresa la respuesta exactamente como la registraste',
            prefixIcon: Icon(Icons.security),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          onChanged: (_) => setState(() => _message = ''),
          onFieldSubmitted: (_) => _verifyAnswer(),
        ),
      ],
    );
  }

  // Widget para paso 3: Nueva contraseña
  Widget _buildPasswordStep() {
    return Column(
      children: [
        TextFormField(
          controller: _newPasswordController,
          decoration: InputDecoration(
            labelText: 'Nueva contraseña',
            hintText: 'Mínimo 6 caracteres',
            prefixIcon: Icon(Icons.lock),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _obscureNewPassword = !_obscureNewPassword);
              },
            ),
          ),
          obscureText: _obscureNewPassword,
          onChanged: (_) => setState(() => _message = ''),
        ),
        SizedBox(height: 20),
        TextFormField(
          controller: _confirmPasswordController,
          decoration: InputDecoration(
            labelText: 'Confirmar contraseña',
            prefixIcon: Icon(Icons.lock_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
              },
            ),
          ),
          obscureText: _obscureConfirmPassword,
          onChanged: (_) => setState(() => _message = ''),
        ),
        
        // Información de seguridad
        SizedBox(height: 30),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recomendaciones de seguridad:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '• Usa al menos 6 caracteres\n'
                '• Combina letras y números\n'
                '• Evita contraseñas comunes\n'
                '• No uses información personal',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}