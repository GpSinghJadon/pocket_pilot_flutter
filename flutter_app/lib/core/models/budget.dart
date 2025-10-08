import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'budget.g.dart';

@JsonSerializable()
class Budget {
  final String? id; // Changed from int to String for Firestore document ID
  @JsonKey(name: 'user_id')
  final String userId; // Changed from int to String for Firebase Auth UID
  final String? name;
  @JsonKey(name: 'category_id')
  final String categoryId; // Changed from int to String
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
    this.id,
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

  // Firestore methods
  factory Budget.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Budget.fromJson({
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
  
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(periodStart) && now.isBefore(periodEnd);
  }
}

@JsonSerializable()
class BudgetCreate {
  final String? name;
  @JsonKey(name: 'category_id')
  final String categoryId; // Changed from int to String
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

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category_id': categoryId,
      'amount': amount.toString(),
      'currency': currency,
      'period_start': periodStart,
      'period_end': periodEnd,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    };
  }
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

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {};
    
    if (name != null) data['name'] = name;
    if (amount != null) data['amount'] = amount.toString();
    if (currency != null) data['currency'] = currency;
    if (periodStart != null) data['period_start'] = periodStart;
    if (periodEnd != null) data['period_end'] = periodEnd;
    
    data['updated_at'] = DateTime.now();
    return data;
  }
}