import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'income.g.dart';

@JsonSerializable()
class Income {
  final String? id; // Changed from int to String for Firestore document ID
  @JsonKey(name: 'user_id')
  final String userId; // Changed from int to String for Firebase Auth UID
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
    this.id,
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

  // Firestore methods
  factory Income.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Income.fromJson({
      'id': doc.id,
      ...data,
    });
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id'); // Remove ID as it's handled by Firestore
    return json;
  }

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

  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount.toString(),
      'currency': currency,
      'income_date': incomeDate,
      'description': description,
      'is_recurring': isRecurring,
      'notes': notes,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    };
  }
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

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {};
    
    if (amount != null) data['amount'] = amount.toString();
    if (currency != null) data['currency'] = currency;
    if (incomeDate != null) data['income_date'] = incomeDate;
    if (description != null) data['description'] = description;
    if (isRecurring != null) data['is_recurring'] = isRecurring;
    if (notes != null) data['notes'] = notes;
    
    data['updated_at'] = DateTime.now();
    return data;
  }
}