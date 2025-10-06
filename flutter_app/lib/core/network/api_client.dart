import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/error.dart';

class ApiClient {
  late final Dio _dio;
  String? _token;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.fullApiUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    // Request interceptor to add auth token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        final exception = _handleDioError(error);
        handler.reject(DioException(
          requestOptions: error.requestOptions,
          error: exception,
          response: error.response,
          type: error.type,
        ));
      },
    ));

    // Logging interceptor for debugging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (object) {
        // You can replace this with your preferred logging solution
        print(object);
      },
    ));
  }

  void setToken(String? token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  // Generic GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Generic POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Generic PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Generic DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Form data POST (for multipart requests like file uploads)
  Future<Response<T>> postFormData<T>(
    String path, {
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Connection timeout. Please check your internet connection.',
          originalError: error,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;

        if (statusCode == 401) {
          return UnauthorizedException(
            'Authentication failed. Please log in again.',
            originalError: error,
          );
        }

        if (statusCode == 422 && data != null) {
          // Handle validation errors
          final validationError = HttpValidationError.fromJson(data);
          final fieldErrors = <String, List<String>>{};
          
          if (validationError.detail != null) {
            for (final detail in validationError.detail!) {
              final field = detail.loc.isNotEmpty ? detail.loc.last.toString() : 'general';
              fieldErrors[field] = fieldErrors[field] ?? [];
              fieldErrors[field]!.add(detail.msg);
            }
          }

          return ValidationException(
            'Validation failed. Please check your input.',
            fieldErrors: fieldErrors,
            originalError: error,
          );
        }

        String message = 'Server error occurred.';
        if (data is Map<String, dynamic> && data['message'] != null) {
          message = data['message'];
        } else if (data is String) {
          message = data;
        }

        return ServerException(
          message,
          statusCode: statusCode,
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return NetworkException(
          'No internet connection. Please check your network settings.',
          originalError: error,
        );

      case DioExceptionType.cancel:
        return AppException(
          'Request was cancelled.',
          originalError: error,
        );

      case DioExceptionType.unknown:
      default:
        return AppException(
          'An unexpected error occurred. Please try again.',
          originalError: error,
        );
    }
  }
}