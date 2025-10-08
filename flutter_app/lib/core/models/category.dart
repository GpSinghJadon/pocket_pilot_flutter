import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'category.g.dart';

@JsonSerializable()
class Category {
  final String? id; // Changed from int to String for Firestore document ID
  @JsonKey(name: 'user_id')
  final String userId; // Changed from int to String for Firebase Auth UID
  final String name;
  final String? icon;
  final String? color;
  final String? description;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Category({
    this.id,
    required this.userId,
    required this.name,
    this.icon,
    this.color,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);

  // Firestore methods
  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category.fromJson({
      'id': doc.id,
      ...data,
    });
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id'); // Remove ID as it's handled by Firestore
    return json;
  }
}

@JsonSerializable()
class CategoryCreate {
  final String name;
  final String? icon;
  final String? color;
  final String? description;

  CategoryCreate({
    required this.name,
    this.icon,
    this.color,
    this.description,
  });

  factory CategoryCreate.fromJson(Map<String, dynamic> json) => _$CategoryCreateFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryCreateToJson(this);

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'icon': icon,
      'color': color,
      'description': description,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    };
  }
}

@JsonSerializable()
class CategoryUpdate {
  final String? name;
  final String? icon;
  final String? color;
  final String? description;

  CategoryUpdate({
    this.name,
    this.icon,
    this.color,
    this.description,
  });

  factory CategoryUpdate.fromJson(Map<String, dynamic> json) => _$CategoryUpdateFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryUpdateToJson(this);

  Map<String, dynamic> toFirestore() {
    final Map<String, dynamic> data = {};
    
    if (name != null) data['name'] = name;
    if (icon != null) data['icon'] = icon;
    if (color != null) data['color'] = color;
    if (description != null) data['description'] = description;
    
    data['updated_at'] = DateTime.now();
    return data;
  }
}