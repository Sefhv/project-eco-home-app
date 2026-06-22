import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class ProductService {
  /// Obtener todos los productos (público)
  static Future<List<Map<String, dynamic>>> getProducts() async {
    final token = await AuthService.getToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productsEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['data']);
    }
    return [];
  }

  /// Crear un producto (requiere admin)
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required double price,
    String? description,
    int stock = 0,
  }) async {
    final token = await AuthService.getToken();
    if (token == null) {
      return {'success': false, 'message': 'No autenticado'};
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productsEndpoint}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': description,
        'stock': stock,
        'available': true,
      }),
    );

    final data = jsonDecode(response.body);
    return {
      'success': response.statusCode == 201,
      'message': data['message'],
      'data': data['data'],
    };
  }
}
