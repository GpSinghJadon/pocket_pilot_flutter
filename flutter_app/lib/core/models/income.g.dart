// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Income _$IncomeFromJson(Map<String, dynamic> json) => Income(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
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
