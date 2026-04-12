class AuthService {
  static Future<void> logout() async {
    // Aquí luego:
    // - limpiar token
    // - cerrar sesión Firebase
    // - limpiar cache
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
