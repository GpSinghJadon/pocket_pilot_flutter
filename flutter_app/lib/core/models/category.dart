import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

@JsonSerializable()
class Category {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String name;
  final String? icon;
  final String? color;
  final String? description;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Category({
    required this.id,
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
}

@JsonSerializable()
class CategoryListResponse {
  final List<Category> categories;
  final int total;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;

  CategoryListResponse({
    required this.categories,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory CategoryListResponse.fromJson(Map<String, dynamic> json) => _$CategoryListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryListResponseToJson(this);
}