import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:depd_mvvm_2025/data/app_exception.dart';
import 'package:depd_mvvm_2025/data/network/base_api_service.dart';
// import 'package:depd_mvvm_2025/shared/shared.dart'; // Hapus/Comment ini karena kita pakai .env
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Wajib import ini

/// Implementasi BaseApiServices yang membaca API KEY dari .env
class NetworkApiServices implements BaseApiServices {
  
  // Konfigurasi URL khusus RajaOngkir Komerce
  final String _baseUrlAuthority = "rajaongkir.komerce.id";
  final String _basePath = "/api/v1";

  // Helper untuk mengambil API Key dari .env
  // Pastikan di file .env namanya adalah API_KEY
  String get _apiKey => dotenv.env['API_KEY'] ?? '';

  // Helper untuk menyusun URL agar aman (otomatis tambah garis miring jika kurang)
  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    String finalPath = "$_basePath$endpoint";
    
    // Cek jika kurang slash di tengah (contoh: /api/v1destination -> /api/v1/destination)
    if (!_basePath.endsWith('/') && !endpoint.startsWith('/')) {
      finalPath = "$_basePath/$endpoint";
    }

    return Uri.https(_baseUrlAuthority, finalPath, queryParams);
  }

  @override
  Future<dynamic> getApiResponse(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      // Gunakan _buildUri agar URL valid
      final uri = _buildUri(endpoint, queryParams);

      _logRequest('GET', uri, _apiKey);

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'key': _apiKey, // <--- MENGGUNAKAN KEY DARI .ENV
        },
      );

      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('No internet connection');
    } on TimeoutException {
      throw FetchDataException('Network request timeout!');
    } catch (e) {
      throw FetchDataException('Unexpected error: $e');
    }
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    try {
      // Gunakan _buildUri agar URL valid
      final uri = _buildUri(endpoint);

      _logRequest('POST', uri, _apiKey, data);

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'key': _apiKey, // <--- MENGGUNAKAN KEY DARI .ENV
        },
        body: data,
      );

      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('No internet connection!');
    } on TimeoutException {
      throw FetchDataException('Network request timeout!');
    } on FormatException {
      throw FetchDataException('Invalid response format!');
    } catch (e) {
      throw FetchDataException('Unexpected error: $e');
    }
  }

  // --- LOGGING ---

  void _logRequest(String method, Uri uri, String apiKey, [dynamic data]) {
    debugPrint("== $method REQUEST ==");
    debugPrint("Final URL: $uri");
    // debugPrint("API Key used: $apiKey"); // Uncomment jika ingin memastikan key terbaca
    if (data != null) {
      debugPrint("Data body: $data");
    }
    debugPrint("");
  }

  void _logResponse(int statusCode, String? contentType, String body) {
    debugPrint("Status code: $statusCode");
    // debugPrint("Body: $body"); // Uncomment untuk melihat raw response
  }

  // --- ERROR HANDLING ---

  dynamic _returnResponse(http.Response response) {
    _logResponse(
      response.statusCode,
      response.headers['content-type'],
      response.body,
    );

    switch (response.statusCode) {
      case 200:
        try {
          final decoded = jsonDecode(response.body);
          if (decoded == null) throw FetchDataException('Empty JSON');
          return decoded;
        } catch (_) {
          throw FetchDataException('Invalid JSON');
        }

      case 400:
        throw BadRequestException(response.body);

      case 401:
      case 403:
        // Pesan Error Spesifik agar kamu tahu jika Key salah
        throw FetchDataException(
            'Unauthorized (401): API Key Invalid atau Salah! Pastikan file .env benar dan tidak ada spasi. Response: ${response.body}');

      case 404:
        throw NotFoundException('Not Found: URL Salah/Endpoint Tidak Ditemukan. ${response.body}');

      case 500:
        throw ServerErrorException('Server error: ${response.body}');

      default:
        throw FetchDataException(
          'Unexpected status ${response.statusCode}: ${response.body}',
        );
    }
  }
}