import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_service.dart';
import 'session_service.dart';

class ProductoMultipart {
  static Future<void> enviar({
    required String method,
    required String path,
    required Map<String, String> fields,
    required Uint8List imagenBytes,
    required String imagenNombre,
  }) async {
    final uri = Uri.parse('${ApiService.baseUrl}$path');
    final req = http.MultipartRequest(method, uri);
    final token = SessionService.instancia.token;
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.fields.addAll(fields);
    final lower = imagenNombre.toLowerCase();
    final mime = lower.endsWith('.png')
        ? MediaType('image', 'png')
        : lower.endsWith('.webp')
            ? MediaType('image', 'webp')
            : MediaType('image', 'jpeg');
    req.files.add(http.MultipartFile.fromBytes(
      'imagen',
      imagenBytes,
      filename: imagenNombre,
      contentType: mime,
    ));
    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();
    Map<String, dynamic> decoded = {};
    try {
      if (body.isNotEmpty) {
        decoded = jsonDecode(body) as Map<String, dynamic>;
      }
    } catch (_) {}
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final msg = decoded['error']?.toString() ??
          decoded['mensaje']?.toString() ??
          'Error al guardar imagen (${streamed.statusCode})';
      throw ApiException(msg, statusCode: streamed.statusCode);
    }
  }
}
