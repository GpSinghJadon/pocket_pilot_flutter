import 'package:json_annotation/json_annotation.dart';

part 'error.g.dart';

@JsonSerializable()
class ApiError {
  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  ApiError({
    required this.message,
    this.code,
    this.details,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) => _$ApiErrorFromJson(json);
  Map<String, dynamic> toJson() => _$ApiErrorToJson(this);
}

@JsonSerializable()
class ValidationError {
  final List<dynamic> loc;
  final String msg;
  final String type;

  ValidationError({
    required this.loc,
    required this.msg,
    required this.type,
  });

  factory ValidationError.fromJson(Map<String, dynamic> json) => _$ValidationErrorFromJson(json);
  Map<String, dynamic> toJson() => _$ValidationErrorToJson(this);
}

@JsonSerializable()
class HttpValidationError {
  final List<ValidationError>? detail;

  HttpValidationError({
    this.detail,
  });

  factory HttpValidationError.fromJson(Map<String, dynamic> json) => _$HttpValidationErrorFromJson(json);
  Map<String, dynamic> toJson() => _$HttpValidationErrorToJson(this);
}

// Custom exceptions for the app
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

class ServerException extends AppException {
  final int? statusCode;

  ServerException(super.message, {this.statusCode, super.code, super.originalError});
}

class UnauthorizedException extends AppException {
  UnauthorizedException(super.message, {super.code, super.originalError});
}

class ValidationException extends AppException {
  final Map<String, List<String>>? fieldErrors;

  ValidationException(super.message, {this.fieldErrors, super.code, super.originalError});
}