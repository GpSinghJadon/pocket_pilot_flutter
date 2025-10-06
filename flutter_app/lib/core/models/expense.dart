import 'package:json_annotation/json_annotation.dart';

part 'expense.g.dart';

@JsonSerializable()
class Expense {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String amount;
  final String currency;
  @JsonKey(name: 'category_id')
  final int categoryId;
  @JsonKey(name: 'expense_date')
  final DateTime expenseDate;
  final String? description;
  final String? merchant;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.categoryId,
    required this.expenseDate,
    this.description,
    this.merchant,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => _$ExpenseFromJson(json);
  Map<String, dynamic> toJson() => _$ExpenseToJson(this);

  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
}

@JsonSerializable()
class ExpenseCreate {
  final dynamic amount;
  final String currency;
  @JsonKey(name: 'category_id')
  final int categoryId;
  @JsonKey(name: 'expense_date')
  final DateTime expenseDate;
  final String? description;
  final String? merchant;
  final String? notes;

  ExpenseCreate({
    required this.amount,
    this.currency = 'USD',
    required this.categoryId,
    required this.expenseDate,
    this.description,
    this.merchant,
    this.notes,
  });

  factory ExpenseCreate.fromJson(Map<String, dynamic> json) => _$ExpenseCreateFromJson(json);
  Map<String, dynamic> toJson() => _$ExpenseCreateToJson(this);
}

@JsonSerializable()
class ExpenseUpdate {
  final dynamic amount;
  final String? currency;
  @JsonKey(name: 'category_id')
  final int? categoryId;
  @JsonKey(name: 'expense_date')
  final DateTime? expenseDate;
  final String? description;
  final String? merchant;
  final String? notes;

  ExpenseUpdate({
    this.amount,
    this.currency,
    this.categoryId,
    this.expenseDate,
    this.description,
    this.merchant,
    this.notes,
  });

  factory ExpenseUpdate.fromJson(Map<String, dynamic> json) => _$ExpenseUpdateFromJson(json);
  Map<String, dynamic> toJson() => _$ExpenseUpdateToJson(this);
}

@JsonSerializable()
class ExpenseListResponse {
  final List<Expense> expenses;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  ExpenseListResponse({
    required this.expenses,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory ExpenseListResponse.fromJson(Map<String, dynamic> json) => _$ExpenseListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ExpenseListResponseToJson(this);
}