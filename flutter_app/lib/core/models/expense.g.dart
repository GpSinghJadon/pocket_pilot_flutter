// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Expense _$ExpenseFromJson(Map<String, dynamic> json) => Expense(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      categoryId: json['category_id'] as String,
      expenseDate: DateTime.parse(json['expense_date'] as String),
      description: json['description'] as String?,
      merchant: json['merchant'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ExpenseToJson(Expense instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'amount': instance.amount,
      'currency': instance.currency,
      'category_id': instance.categoryId,
      'expense_date': instance.expenseDate.toIso8601String(),
      'description': instance.description,
      'merchant': instance.merchant,
      'notes': instance.notes,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

ExpenseCreate _$ExpenseCreateFromJson(Map<String, dynamic> json) =>
    ExpenseCreate(
      amount: json['amount'],
      currency: json['currency'] as String? ?? 'USD',
      categoryId: json['category_id'] as String,
      expenseDate: DateTime.parse(json['expense_date'] as String),
      description: json['description'] as String?,
      merchant: json['merchant'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$ExpenseCreateToJson(ExpenseCreate instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'currency': instance.currency,
      'category_id': instance.categoryId,
      'expense_date': instance.expenseDate.toIso8601String(),
      'description': instance.description,
      'merchant': instance.merchant,
      'notes': instance.notes,
    };

ExpenseUpdate _$ExpenseUpdateFromJson(Map<String, dynamic> json) =>
    ExpenseUpdate(
      amount: json['amount'],
      currency: json['currency'] as String?,
      categoryId: json['category_id'] as String?,
      expenseDate: json['expense_date'] == null
          ? null
          : DateTime.parse(json['expense_date'] as String),
      description: json['description'] as String?,
      merchant: json['merchant'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$ExpenseUpdateToJson(ExpenseUpdate instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'currency': instance.currency,
      'category_id': instance.categoryId,
      'expense_date': instance.expenseDate?.toIso8601String(),
      'description': instance.description,
      'merchant': instance.merchant,
      'notes': instance.notes,
    };
