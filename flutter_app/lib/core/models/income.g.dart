// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Income _$IncomeFromJson(Map<String, dynamic> json) => Income(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      incomeDate: DateTime.parse(json['income_date'] as String),
      description: json['description'] as String?,
      isRecurring: json['is_recurring'] as bool,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$IncomeToJson(Income instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'amount': instance.amount,
      'currency': instance.currency,
      'income_date': instance.incomeDate.toIso8601String(),
      'description': instance.description,
      'is_recurring': instance.isRecurring,
      'notes': instance.notes,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

IncomeCreate _$IncomeCreateFromJson(Map<String, dynamic> json) => IncomeCreate(
      amount: json['amount'],
      currency: json['currency'] as String? ?? 'USD',
      incomeDate: DateTime.parse(json['income_date'] as String),
      description: json['description'] as String?,
      isRecurring: json['is_recurring'] as bool? ?? false,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$IncomeCreateToJson(IncomeCreate instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'currency': instance.currency,
      'income_date': instance.incomeDate.toIso8601String(),
      'description': instance.description,
      'is_recurring': instance.isRecurring,
      'notes': instance.notes,
    };

IncomeUpdate _$IncomeUpdateFromJson(Map<String, dynamic> json) => IncomeUpdate(
      amount: json['amount'],
      currency: json['currency'] as String?,
      incomeDate: json['income_date'] == null
          ? null
          : DateTime.parse(json['income_date'] as String),
      description: json['description'] as String?,
      isRecurring: json['is_recurring'] as bool?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$IncomeUpdateToJson(IncomeUpdate instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'currency': instance.currency,
      'income_date': instance.incomeDate?.toIso8601String(),
      'description': instance.description,
      'is_recurring': instance.isRecurring,
      'notes': instance.notes,
    };

IncomeListResponse _$IncomeListResponseFromJson(Map<String, dynamic> json) =>
    IncomeListResponse(
      incomeRecords: (json['income_records'] as List<dynamic>)
          .map((e) => Income.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['page_size'] as num).toInt(),
    );

Map<String, dynamic> _$IncomeListResponseToJson(IncomeListResponse instance) =>
    <String, dynamic>{
      'income_records': instance.incomeRecords,
      'total': instance.total,
      'page': instance.page,
      'page_size': instance.pageSize,
    };
