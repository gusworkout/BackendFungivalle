import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class HongoService {
  //static const String baseUrl = 'http://localhost:8000/api/v1/hongos';
  static const String baseUrl = 'http://10.224.12.20:8000/api/v1/hongos';
  //static const String baseUrl = 'http://10.67.2.183:8000/api/v1/hongos';//Pruebas
  
  // Identificar hongo
  static Future<Map<String, dynamic>> identificarHongo(File imagen) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/identificar')
      );
      
      var multipartFile = await http.MultipartFile.fromPath(
        'file',
        imagen.path,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'error': 'Error ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
  
  // Obtener especies disponibles
  static Future<List<dynamic>> getEspecies() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/especies'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['especies'];
      }
      return [];
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }
  
  // Verificar estado
  static Future<Map<String, dynamic>> getEstado() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/estado'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {};
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}