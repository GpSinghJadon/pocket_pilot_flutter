import 'package:json_annotation/json_annotation.dart';

part 'budget.g.dart';

@JsonSerializable()
class Budget {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String? name;
  @JsonKey(name: 'category_id')
  final int categoryId;
  final String amount;
  final String currency;
  @JsonKey(name: 'period_start')
  final DateTime periodStart;
  @JsonKey(name: 'period_end')
  final DateTime periodEnd;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Budget({
    required this.id,
    required this.userId,
    this.name,
    required this.categoryId,
    required this.amount,
    required this.currency,
    required this.periodStart,
    required this.periodEnd,
    required this.createdAt,
    this.updatedAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json) => _$BudgetFromJson(json);
  Map<String, dynamic> toJson() => _$BudgetToJson(this);

  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
  
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(periodStart) && now.isBefore(periodEnd);
  }
}

@JsonSerializable()
class BudgetCreate {
  final String? name;
  @JsonKey(name: 'category_id')
  final int categoryId;
  final dynamic amount;
  final String currency;
  @JsonKey(name: 'period_start')
  final DateTime periodStart;
  @JsonKey(name: 'period_end')
  final DateTime periodEnd;

  BudgetCreate({
    this.name,
    required this.categoryId,
    required this.amount,
    this.currency = 'USD',
    required this.periodStart,
    required this.periodEnd,
  });

  factory BudgetCreate.fromJson(Map<String, dynamic> json) => _$BudgetCreateFromJson(json);
  Map<String, dynamic> toJson() => _$BudgetCreateToJson(this);
}

@JsonSerializable()
class BudgetUpdate {
  final String? name;
  final dynamic amount;
  final String? currency;
  @JsonKey(name: 'period_start')
  final DateTime? periodStart;
  @JsonKey(name: 'period_end')
  final DateTime? periodEnd;

  BudgetUpdate({
    this.name,
    this.amount,
    this.currency,
    this.periodStart,
    this.periodEnd,
  });

  factory BudgetUpdate.fromJson(Map<String, dynamic> json) => _$BudgetUpdateFromJson(json);
  Map<String, dynamic> toJson() => _$BudgetUpdateToJson(this);
}

@JsonSerializable()
class BudgetListResponse {
  final List<Budget> budgets;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  BudgetListResponse({
    required this.budgets,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory BudgetListResponse.fromJson(Map<String, dynamic> json) => _$BudgetListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$BudgetListResponseToJson(this);
}