import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';

class CategoriesService {
  final String? accessToken;

  CategoriesService({this.accessToken});

  Future<List<Map<String, dynamic>>> getCategories() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.categoriesEndpoint}');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': accessToken != null ? 'Bearer $accessToken' : '',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is List) {
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      } else if (data['categories'] is List) {
        return (data['categories'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<Map<String, dynamic>> getCategoryStats(int categoryId) async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.categoriesEndpoint}/$categoryId/stats');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': accessToken != null ? 'Bearer $accessToken' : '',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load category stats');
    }
  }
}