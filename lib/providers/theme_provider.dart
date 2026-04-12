import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  ThemeMode _themeMode = ThemeMode.light;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _themeMode;

  // Constructor
  ThemeProvider() {
    _loadTheme();
  }

  // Cargar tema desde SharedPreferences
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark_mode') ?? false;
    _themeMode = _isDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Cambiar tema
  Future<void> toggleDarkMode(bool value, {bool syncWithBackend = true}) async {
    _isDarkMode = value;
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    
    // Guardar localmente
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    
    // Sincronizar con backend si es necesario
    if (syncWithBackend) {
      try {
        await ApiService.toggleDarkMode(value);
        print("✅ Tema oscuro sincronizado con backend: $value");
      } catch (e) {
        print("⚠️ Error sincronizando con backend: $e");
        // Revertir localmente si falla
        _isDarkMode = !value;
        _themeMode = _isDarkMode ? ThemeMode.dark : ThemeMode.light;
        await prefs.setBool('dark_mode', _isDarkMode);
      }
    }
    
    notifyListeners();
  }

  // Cargar desde backend (al iniciar sesión)
  Future<void> loadFromBackend() async {
    try {
      final profile = await ApiService.getProfile();
      final darkModeFromBackend = profile['dark_mode'] ?? false;
      
      if (darkModeFromBackend != _isDarkMode) {
        await toggleDarkMode(darkModeFromBackend, syncWithBackend: false);
      }
    } catch (e) {
      print("⚠️ Error cargando tema desde backend: $e");
    }
  }
}