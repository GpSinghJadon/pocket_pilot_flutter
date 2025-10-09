import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';

class BudgetsService {
  final String? accessToken;

  BudgetsService({this.accessToken});

  Future<List<Map<String, dynamic>>> getBudgets({int? month, int? year}) async {
    final uri = Uri.parse(
      '${AppConfig.fullApiUrl}${AppConfig.budgetsEndpoint}',
    ).replace(
      queryParameters: {
        if (month != null) 'month': month.toString(),
        if (year != null) 'year': year.toString(),
      },
    );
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
      } else if (data['budgets'] is List) {
        return (data['budgets'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to load budgets');
    }
  }

  Future<List<Map<String, dynamic>>> getBudgetAnalytics() async {
    final uri = Uri.parse(
      '${AppConfig.fullApiUrl}${AppConfig.budgetsAnalyticsEndpoint}',
    );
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
      }
      return [];
    } else {
      throw Exception('Failed to load budget analytics');
    }
  }
}
