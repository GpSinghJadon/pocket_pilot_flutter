// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Budget _$BudgetFromJson(Map<String, dynamic> json) => Budget(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      name: json['name'] as String?,
      categoryId: (json['category_id'] as num).toInt(),
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      periodStart: DateTime.parse(json['period_start'] as String),
      periodEnd: DateTime.parse(json['period_end'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$BudgetToJson(Budget instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'category_id': instance.categoryId,
      'amount': instance.amount,
      'currency': instance.currency,
      'period_start': instance.periodStart.toIso8601String(),
      'period_end': instance.periodEnd.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

BudgetCreate _$BudgetCreateFromJson(Map<String, dynamic> json) => BudgetCreate(
      name: json['name'] as String?,
      categoryId: (json['category_id'] as num).toInt(),
      amount: json['amount'],
      currency: json['currency'] as String? ?? 'USD',
      periodStart: DateTime.parse(json['period_start'] as String),
      periodEnd: DateTime.parse(json['period_end'] as String),
    );

Map<String, dynamic> _$BudgetCreateToJson(BudgetCreate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'category_id': instance.categoryId,
      'amount': instance.amount,
      'currency': instance.currency,
      'period_start': instance.periodStart.toIso8601String(),
      'period_end': instance.periodEnd.toIso8601String(),
    };

BudgetUpdate _$BudgetUpdateFromJson(Map<String, dynamic> json) => BudgetUpdate(
      name: json['name'] as String?,
      amount: json['amount'],
      currency: json['currency'] as String?,
      periodStart: json['period_start'] == null
          ? null
          : DateTime.parse(json['period_start'] as String),
      periodEnd: json['period_end'] == null
          ? null
          : DateTime.parse(json['period_end'] as String),
    );

Map<String, dynamic> _$BudgetUpdateToJson(BudgetUpdate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'amount': instance.amount,
      'currency': instance.currency,
      'period_start': instance.periodStart?.toIso8601String(),
      'period_end': instance.periodEnd?.toIso8601String(),
    };

BudgetListResponse _$BudgetListResponseFromJson(Map<String, dynamic> json) =>
    BudgetListResponse(
      budgets: (json['budgets'] as List<dynamic>)
          .map((e) => Budget.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['page_size'] as num).toInt(),
    );

Map<String, dynamic> _$BudgetListResponseToJson(BudgetListResponse instance) =>
    <String, dynamic>{
      'budgets': instance.budgets,
      'total': instance.total,
      'page': instance.page,
      'page_size': instance.pageSize,
    };
