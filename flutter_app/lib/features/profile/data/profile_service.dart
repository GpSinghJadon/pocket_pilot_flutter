import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';

class ProfileService {
  final String? accessToken;

  ProfileService({this.accessToken});

  Future<Map<String, dynamic>> getUserProfile() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.userMeEndpoint}');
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
      throw Exception('Failed to load user profile');
    }
  }

  Future<Map<String, dynamic>> getUserPreferences() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.userPreferencesEndpoint}');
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
      throw Exception('Failed to load user preferences');
    }
  }

  Future<Map<String, dynamic>> getUserSecurity() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.userSecurityEndpoint}');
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
      throw Exception('Failed to load user security settings');
    }
  }

  Future<Map<String, dynamic>> getSupportInfo() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.supportEndpoint}');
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
      throw Exception('Failed to load support info');
    }
  }
}