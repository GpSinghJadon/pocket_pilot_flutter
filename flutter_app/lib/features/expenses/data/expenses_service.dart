import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';

class ExpensesService {
  final String? accessToken;

  ExpensesService({this.accessToken});

  Future<Map<String, dynamic>> getExpenses({
    int? categoryId,
    String? startDate,
    String? endDate,
    String? merchant,
    int page = 1,
    int pageSize = 10,
  }) async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.expensesEndpoint}').replace(
      queryParameters: {
        if (categoryId != null) 'category_id': categoryId.toString(),
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (merchant != null) 'merchant': merchant,
        'page': page.toString(),
        'page_size': pageSize.toString(),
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
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load expenses');
    }
  }

  Future<List<dynamic>> getExpensesByCategory(int categoryId) async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.expensesEndpoint}/by-category/$categoryId');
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
      throw Exception('Failed to load expenses by category');
    }
  }

  Future<List<dynamic>> getExpensesByDateRange(String startDate, String endDate) async {
    final uri = Uri.parse('${AppConfig.fullApiUrl}${AppConfig.expensesEndpoint}/by-date-range/').replace(
      queryParameters: {
        'start_date': startDate,
        'end_date': endDate,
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
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load expenses by date range');
    }
  }
}
