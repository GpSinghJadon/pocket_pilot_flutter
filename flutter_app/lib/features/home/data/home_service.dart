import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';

class HomeService {
  final String? accessToken;

  HomeService({this.accessToken});

  Future<Map<String, dynamic>> getOverview() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.overviewEndpoint}');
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
      throw Exception('Failed to load overview');
    }
  }

  Future<List<Map<String, dynamic>>> getRecentTransactions() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.transactionsRecentEndpoint}');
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
      } else if (data['transactions'] is List) {
        return (data['transactions'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load recent transactions');
    }
  }

  Future<List<Map<String, dynamic>>> getBudgetAlerts() async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.budgetsAlertsEndpoint}');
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
      } else if (data['alerts'] is List) {
        return (data['alerts'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load budget alerts');
    }
  }
}
