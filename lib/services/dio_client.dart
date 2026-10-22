import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({required this.message, this.statusCode, this.data});

  @override
  String toString() => 'ApiException: $message (StatusCode: $statusCode)';
}

class DioClient {
  static const String defaultBaseUrl = 'https://nyxoratechnology.com/';
  static const String devBaseUrl = 'http://localhost:3000';

  late final Dio _dio;
  static DioClient? _instance;
  String? _sessionToken;

  factory DioClient({String? baseUrl}) {
    _instance ??= DioClient._internal(baseUrl: baseUrl ?? defaultBaseUrl);
    return _instance!;
  }

  DioClient._internal({required String baseUrl}) {
    final options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(options);
    _dio.interceptors.add(CookieManager(CookieJar()));

    // Attach Interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Retrieve saved Auth Token or API Key from SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          final token = _sessionToken ?? prefs.getString('auth_token');
          final apiKey = prefs.getString('x_api_key');

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (apiKey != null && apiKey.isNotEmpty) {
            options.headers['X-API-Key'] = apiKey;
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          String errorMessage = 'An unexpected error occurred';
          int? statusCode = e.response?.statusCode;
          dynamic responseData = e.response?.data;

          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout) {
            errorMessage = 'Connection timed out. Please check your network.';
          } else if (e.type == DioExceptionType.connectionError) {
            errorMessage = 'Unable to connect to Nyxora server.';
          } else if (e.response != null) {
            if (responseData is Map && responseData.containsKey('message')) {
              errorMessage = responseData['message'].toString();
            } else {
              switch (statusCode) {
                case 400:
                  errorMessage = 'Bad Request. Please verify your input.';
                  break;
                case 401:
                  errorMessage = 'Unauthorized. Please login again.';
                  break;
                case 403:
                  errorMessage = 'Forbidden. Access denied.';
                  break;
                case 404:
                  errorMessage = 'Requested resource not found.';
                  break;
                case 409:
                  errorMessage = 'Conflict. Record already exists.';
                  break;
                case 413:
                  errorMessage =
                  'File payload exceeds maximum allowed size (500 MB).';
                  break;
                case 500:
                case 502:
                case 503:
                  errorMessage = 'Server error. Please try again later.';
                  break;
                default:
                  errorMessage =
                  'Server returned error status code: $statusCode';
              }
            }
          }

          return handler.next(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: ApiException(
                message: errorMessage,
                statusCode: statusCode,
                data: responseData,
              ),
            ),
          );
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<void> setAuthToken(String token, {required bool persist}) async {
    _sessionToken = token;
    final prefs = await SharedPreferences.getInstance();
    if (persist) {
      await prefs.setString('auth_token', token);
    } else {
      await prefs.remove('auth_token');
    }
  }

  Future<void> clearAuthToken() async {
    _sessionToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Generic GET request
  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'HTTP GET Error');
    }
  }

  // Generic POST request
  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'HTTP POST Error');
    }
  }

  // Generic PUT request
  Future<Response> put(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'HTTP PUT Error');
    }
  }

  // Generic PATCH request
  Future<Response> patch(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'HTTP PATCH Error');
    }
  }

  // Generic DELETE request
  Future<Response> delete(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'HTTP DELETE Error');
    }
  }

  // Multipart form upload request
  Future<Response> uploadMultipart(
      String path, {
        required FormData formData,
        ProgressCallback? onSendProgress,
      }) async {
    try {
      return await _dio.post(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(message: e.message ?? 'Multipart Upload Error');
    }
  }
}