import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'expense.g.dart';

@JsonSerializable()
class Expense {
  final String? id; // Changed from int to String for Firestore document ID
  @JsonKey(name: 'user_id')
  final String userId; // Changed from int to String for Firebase Auth UID
  final String amount;
  final String currency;
  @JsonKey(name: 'category_id')
  final String categoryId; // Changed from int to String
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
    this.id,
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

  // Firestore methods
  factory Expense.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Expense.fromJson({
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
class ExpenseCreate {
  final dynamic amount;
  final String currency;
  @JsonKey(name: 'category_id')
  final String categoryId; // Changed from int to String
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

  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount.toString(),
      'currency': currency,
      'category_id': categoryId,
      'expense_date': expenseDate,
      'description': description,
      'merchant': merchant,
      'notes': notes,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    };
  }
}

@JsonSerializable()
class ExpenseUpdate {
  final dynamic amount;
  final String? currency;
  @JsonKey(name: 'category_id')
  final String? categoryId; // Changed from int to String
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

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {};
    
    if (amount != null) data['amount'] = amount.toString();
    if (currency != null) data['currency'] = currency;
    if (categoryId != null) data['category_id'] = categoryId;
    if (expenseDate != null) data['expense_date'] = expenseDate;
    if (description != null) data['description'] = description;
    if (merchant != null) data['merchant'] = merchant;
    if (notes != null) data['notes'] = notes;
    
    data['updated_at'] = DateTime.now();
    return data;
  }
}