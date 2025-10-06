import 'package:json_annotation/json_annotation.dart';

part 'income.g.dart';

@JsonSerializable()
class Income {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String amount;
  final String currency;
  @JsonKey(name: 'income_date')
  final DateTime incomeDate;
  final String? description;
  @JsonKey(name: 'is_recurring')
  final bool isRecurring;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Income({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.incomeDate,
    this.description,
    required this.isRecurring,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory Income.fromJson(Map<String, dynamic> json) => _$IncomeFromJson(json);
  Map<String, dynamic> toJson() => _$IncomeToJson(this);

  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
}

@JsonSerializable()
class IncomeCreate {
  final dynamic amount;
  final String currency;
  @JsonKey(name: 'income_date')
  final DateTime incomeDate;
  final String? description;
  @JsonKey(name: 'is_recurring')
  final bool isRecurring;
  final String? notes;

  IncomeCreate({
    required this.amount,
    this.currency = 'USD',
    required this.incomeDate,
    this.description,
    this.isRecurring = false,
    this.notes,
  });

  factory IncomeCreate.fromJson(Map<String, dynamic> json) => _$IncomeCreateFromJson(json);
  Map<String, dynamic> toJson() => _$IncomeCreateToJson(this);
}

@JsonSerializable()
class IncomeUpdate {
  final dynamic amount;
  final String? currency;
  @JsonKey(name: 'income_date')
  final DateTime? incomeDate;
  final String? description;
  @JsonKey(name: 'is_recurring')
  final bool? isRecurring;
  final String? notes;

  IncomeUpdate({
    this.amount,
    this.currency,
    this.incomeDate,
    this.description,
    this.isRecurring,
    this.notes,
  });

  factory IncomeUpdate.fromJson(Map<String, dynamic> json) => _$IncomeUpdateFromJson(json);
  Map<String, dynamic> toJson() => _$IncomeUpdateToJson(this);
}

@JsonSerializable()
class IncomeListResponse {
  @JsonKey(name: 'income_records')
  final List<Income> incomeRecords;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  IncomeListResponse({
    required this.incomeRecords,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory IncomeListResponse.fromJson(Map<String, dynamic> json) => _$IncomeListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$IncomeListResponseToJson(this);
}