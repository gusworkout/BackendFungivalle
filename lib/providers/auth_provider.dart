import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  // Inicializar sesión desde SharedPreferences
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null) {
      try {
        final userData = await ApiService.getCurrentUser();
        _user = User.fromJson(userData);
      } catch (e) {
        // Token inválido, limpiar
        await ApiService.logout();
      }
    }
    notifyListeners();
  }

  // Registro
  Future<bool> register({
    required String email,
    required String fullName,
    required String password,
    int? securityQuestionId,
    String? securityAnswer,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.registerUser(
        email,
        fullName,
        password,
        securityQuestionId: securityQuestionId,
        securityAnswer: securityAnswer,
      );

      // Auto-login después del registro
      return await login(email: email, password: password);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login
  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.loginUser(email, password);

      // Obtener información del usuario
      final userData = await ApiService.getCurrentUser();
      _user = User.fromJson(userData);

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    await ApiService.logout();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Limpiar errores
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void updateProfileData(Map<String, dynamic> newData) {
    if (_user != null) {
      // Actualizar datos del usuario localmente
      _user = User.fromJson({..._user!.toJson(), ...newData});
      notifyListeners();
    }
  }

  Future<bool> resetPasswordWithQuestion({
    required String email,
    required String securityAnswer,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.resetPasswordWithSecurity(
        email: email,
        securityAnswer: securityAnswer,
        newPassword: newPassword,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
