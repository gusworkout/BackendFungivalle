import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  //static const String _baseUrl = 'http://10.0.2.2:8000'; // Para emulador Android
  static const String _baseUrl = 'http://10.224.12.20:8000';
  //static const String _baseUrl = 'http://10.224.12.20:8000'; //Pruebas
  // static const String _baseUrl = 'http://localhost:8000'; // Para iOS/web
  //static const String _baseUrl = 'http://192.168.1.8:8000'; // Para dispositivo físico (tu IP local)

  // ===== ENDPOINTS DE HONGOS =====
  static Future<Map<String, dynamic>> identifyBySimilarity(
    File imageFile,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/v1/hallazgos/identificar-por-similitud'),
      );

      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'success': false};
    } catch (e) {
      print('Error en identifyBySimilarity: $e');
      return {'success': false};
    }
  }

  static Future<List<dynamic>> getPendingSpecies({int minVotes = 3}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/api/v1/hallazgos/especies-pendientes?min_votes=$minVotes',
        ),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print('Error obteniendo especies pendientes: $e');
      return [];
    }
  }

  /// Identifica un hongo a partir de una imagen
  static Future<Map<String, dynamic>> identifyFungi(File imageFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/v1/hongos/identificar'),
      );

      // Adjuntar la imagen
      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      // Enviar petición
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Error en identifyFungi: $e');
      rethrow;
    }
  }

  /// Obtiene la lista de especies disponibles
  static Future<List<dynamic>> getSpecies() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/v1/hongos/especies'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['especies'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error en getSpecies: $e');
      return [];
    }
  }

  /// Verifica el estado del modelo
  static Future<Map<String, dynamic>> getModelStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/v1/hongos/estado'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'error': 'Error ${response.statusCode}'};
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // ===== ENDPOINTS DE HALLAZGOS (ya existentes) =====

  static Future<List<dynamic>> getRecentFindings(int userId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/api/v1/hallazgos/recientes?user_id=$userId',
        ), // ← Query parameter
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 URL: $_baseUrl/api/v1/hallazgos/recientes?user_id=$userId');
      print('📡 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Error: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error obteniendo hallazgos: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> saveFinding({
    required String speciesName,
    required double confidence,
    required String imagePath,
    String? notes,
    double? latitude,
    double? longitude,
    String? location,
    int? userId,
    String? userSuggestion,
  }) async {
    try {
      // Crear form data para enviar imagen y datos
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/v1/hallazgos/guardar'),
      );

      // Adjuntar la imagen
      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        imagePath,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      // Adjuntar datos en JSON
      request.fields['species_name'] = speciesName;
      request.fields['confidence_score'] = confidence.toString();
      if (notes != null) request.fields['user_notes'] = notes;
      if (latitude != null) request.fields['latitude'] = latitude.toString();
      if (longitude != null) request.fields['longitude'] = longitude.toString();
      if (location != null) request.fields['location_name'] = location;
      if (userId != null) request.fields['user_id'] = userId.toString();
      if (userSuggestion != null)
        request.fields['user_suggestion'] = userSuggestion;

      print('📡 Guardando hallazgo:');
      print('   User ID: $userId');
      print('   Especie: $speciesName');
      print('   Confianza: $confidence');
      if (userSuggestion != null) print('   Sugerencia: $userSuggestion');

      // Enviar
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('📡 Status: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error en saveFinding: $e');
      rethrow;
    }
  }

  // Headers comunes
  static Map<String, String> _headers = {'Content-Type': 'application/json'};

  // Obtener token de SharedPreferences
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Guardar token en SharedPreferences
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // Eliminar token (logout)
  static Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ----------------- AUTH ENDPOINTS -----------------

  // Registro de usuario MODIFICADO
  static Future<Map<String, dynamic>> registerUser(
    String email,
    String fullName,
    String password, {
    int? securityQuestionId, // NUEVO parámetro opcional
    String? securityAnswer, // NUEVO parámetro opcional
  }) async {
    final url = Uri.parse('$_baseUrl/auth/register');

    // Crear cuerpo de la petición
    final Map<String, dynamic> body = {
      'email': email,
      'full_name': fullName,
      'password': password,
    };

    // Agregar pregunta de seguridad si se proporciona
    if (securityQuestionId != null && securityAnswer != null) {
      body['security_question_id'] = securityQuestionId;
      body['security_answer'] = securityAnswer;
    }

    print('📤 Enviando registro con body: $body'); // Para debug

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final errorData = jsonDecode(response.body);
      final errorMessage =
          errorData['detail'] ?? 'Error en registro: ${response.statusCode}';
      throw Exception(errorMessage);
    }
  }

  // Login de usuario
  static Future<Map<String, dynamic>> loginUser(
    String email,
    String password,
  ) async {
    final url = Uri.parse('$_baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: 'username=$email&password=$password',
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final token = data['access_token'];
      await _saveToken(token);

      return data;
    } else if (response.statusCode == 401) {
      throw Exception('Correo o contraseña incorrectos');
    } else if (response.statusCode == 400) {
      throw Exception('Datos inválidos');
    } else {
      throw Exception('Error del servidor, intenta nuevamente');
    }
  }

  // Obtener información del usuario actual
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/auth/me');

    final response = await http.get(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener usuario: ${response.statusCode}');
    }
  }

  // ----------------- FUNGI ENDPOINTS -----------------

  /*
  // Identificar hongo desde imagen
  static Future<Map<String, dynamic>> identifyFungi(File imageFile) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/fungi/identify');

    // Crear request multipart
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    // Agregar archivo
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        filename: 'fungi_image.jpg',
      ),
    );

    // Enviar request
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error en identificación: ${response.statusCode}');
    }
  }*/

  // Obtener todas las especies
  static Future<List<dynamic>> getFungiSpecies() async {
    final token = await _getToken();

    final url = Uri.parse('$_baseUrl/fungi/species');

    final headers = token != null
        ? {'Authorization': 'Bearer $token', ..._headers}
        : _headers;

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener especies: ${response.statusCode}');
    }
  }

  // Crear un hallazgo
  static Future<Map<String, dynamic>> createFinding({
    int? speciesId,
    double? latitude,
    double? longitude,
    String? locationName,
    String? userNotes,
    String? imageBase64,
  }) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/fungi/findings');

    final response = await http.post(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
      body: jsonEncode({
        'species_id': speciesId,
        'latitude': latitude,
        'longitude': longitude,
        'location_name': locationName,
        'user_notes': userNotes,
        'image_base64': imageBase64,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al crear hallazgo: ${response.statusCode}');
    }
  }

  // Obtener mis hallazgos
  static Future<List<dynamic>> getMyFindings() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/fungi/findings/my');

    final response = await http.get(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener hallazgos: ${response.statusCode}');
    }
  }

  /*
  // Obtener hallazgos recientes
  static Future<List<dynamic>> getRecentFindings() async {
    final url = Uri.parse('$_baseUrl/fungi/findings/recent');

    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Error al obtener hallazgos recientes: ${response.statusCode}',
      );
    }
  }*/

  // Logout
  static Future<void> logout() async {
    await _removeToken();
  }

  // Verificar si hay sesión activa
  static Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null;
  }

  // Obtener token actual
  static Future<String?> getToken() async {
    return await _getToken();
  }

  // Password Reset
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final url = Uri.parse('$_baseUrl/auth/forgot-password');

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> verifyResetToken(String token) async {
    final url = Uri.parse('$_baseUrl/auth/verify-reset-token');

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({'token': token}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
    String token,
    String newPassword,
  ) async {
    final url = Uri.parse('$_baseUrl/auth/reset-password');

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({'token': token, 'new_password': newPassword}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  // Profile Methods
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/me');

    final response = await http.get(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/update');

    final response = await http.put(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> uploadProfileImage(File imageFile) async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/upload-image');

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/change-password');

    final response = await http.post(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> changeEmail(
    String newEmail,
    String password,
  ) async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/change-email');

    final response = await http.post(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
      body: jsonEncode({'new_email': newEmail, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> toggleDarkMode(bool darkMode) async {
    final token = await _getToken();
    if (token == null) throw Exception('No autenticado');

    final url = Uri.parse('$_baseUrl/profile/toggle-dark-mode');

    print("🌙 Enviando modo oscuro: $darkMode");

    try {
      // Usar FormData (x-www-form-urlencoded) en lugar de JSON
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'dark_mode=$darkMode',
      );

      print("📥 Respuesta modo oscuro: ${response.statusCode}");
      print("📄 Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print("❌ Error en toggleDarkMode: $e");
      rethrow;
    }
  }

  static String getFullImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return ''; // O una URL de imagen por defecto
    }

    // Si la URL ya es completa, devolverla tal cual
    if (relativePath.startsWith('http')) {
      return relativePath;
    }

    // Si es relativa, agregar baseUrl
    return '$_baseUrl$relativePath';
  }

  // =================== SECURITY QUESTION ENDPOINTS ===================

  // Obtener preguntas de seguridad disponibles
  static Future<List<dynamic>> getSecurityQuestions() async {
    final url = Uri.parse('$_baseUrl/security/questions');

    print('🔐 Obteniendo preguntas de seguridad');

    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['questions'];
    } else {
      throw Exception(
        'Error al obtener preguntas de seguridad: ${response.statusCode}',
      );
    }
  }

  // Obtener pregunta de seguridad de un usuario
  static Future<Map<String, dynamic>> getUserSecurityQuestion(
    String email,
  ) async {
    final url = Uri.parse('$_baseUrl/security/get-question/$email');

    print('🔍 Obteniendo pregunta para: $email');

    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Error al obtener pregunta de usuario: ${response.statusCode}',
      );
    }
  }

  // Verificar respuesta de seguridad
  static Future<Map<String, dynamic>> verifySecurityAnswer({
    required String email,
    required String securityAnswer,
  }) async {
    final url = Uri.parse('$_baseUrl/security/verify-answer');

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({'email': email, 'security_answer': securityAnswer}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final errorData = jsonDecode(response.body);
      final errorMessage =
          errorData['detail'] ??
          'Error verificando respuesta: ${response.statusCode}';
      throw Exception(errorMessage);
    }
  }

  // Restablecer contraseña con pregunta de seguridad
  static Future<Map<String, dynamic>> resetPasswordWithSecurity({
    required String email,
    required String securityAnswer,
    required String newPassword,
  }) async {
    final url = Uri.parse('$_baseUrl/security/reset-password');

    print('🔄 Restableciendo contraseña para: $email');

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'security_answer': securityAnswer,
        'new_password': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final errorData = jsonDecode(response.body);
      final errorMessage =
          errorData['detail'] ??
          'Error al restablecer contraseña: ${response.statusCode}';
      throw Exception(errorMessage);
    }
  }

  // Verificar si usuario tiene pregunta configurada
  static Future<Map<String, dynamic>> checkUserHasSecurityQuestion(
    int userId,
  ) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/security/user-has-question/$userId');

    final response = await http.get(
      url,
      headers: {..._headers, 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error verificando pregunta: ${response.statusCode}');
    }
  }

  ////////////////Reentrenamiento del modelo (solo admin)////////////////
  static Future<Map<String, dynamic>> reentrenarModelo({
    int minSugerencias = 3,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$_baseUrl/api/v1/hallazgos/reentrenar?min_sugerencias=$minSugerencias',
        ),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 Status: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Error ${response.statusCode}'};
      }
    } catch (e) {
      print('Error reentrenando: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getEstadoReentrenamiento() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/v1/hallazgos/estado-reentrenamiento'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {};
    } catch (e) {
      print('Error obteniendo estado: $e');
      return {};
    }
  }

  // Función para obtener la URL completa de la imagen
  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    // Si ya es una URL completa, devolverla
    if (imagePath.startsWith('http')) return imagePath;
    // Si es una ruta relativa, construir la URL completa
    return '$_baseUrl$imagePath';
  }

  static Future<Map<String, dynamic>> deleteFinding({
    required int findingId,
    required int userId,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse(
          '$_baseUrl/api/v1/hallazgos/eliminar/$findingId?user_id=$userId',
        ),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 Status: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('❌ Error en deleteFinding: $e');
      rethrow;
    }
  }
}
