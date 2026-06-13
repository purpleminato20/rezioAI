import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:3000';
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  static Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
    int retryCount = 0,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 500 && retryCount < maxRetries) {
        // Retry on server error
        await Future.delayed(retryDelay);
        return post(endpoint, body: body, retryCount: retryCount + 1);
      } else {
        throw ApiException(
          message: 'API Hatası: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      if (retryCount < maxRetries) {
        await Future.delayed(retryDelay);
        return post(endpoint, body: body, retryCount: retryCount + 1);
      }
      throw ApiException(
        message: 'Bağlantı hatası: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(
        message: 'Beklenmeyen hata: $e',
        originalError: e,
      );
    }
  }

  static Future<dynamic> get(String endpoint, {int retryCount = 0}) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final response = await http.get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 500 && retryCount < maxRetries) {
        await Future.delayed(retryDelay);
        return get(endpoint, retryCount: retryCount + 1);
      } else {
        throw ApiException(
          message: 'API Hatası: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      if (retryCount < maxRetries) {
        await Future.delayed(retryDelay);
        return get(endpoint, retryCount: retryCount + 1);
      }
      throw ApiException(
        message: 'Bağlantı hatası: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(
        message: 'Beklenmeyen hata: $e',
        originalError: e,
      );
    }
  }
}
