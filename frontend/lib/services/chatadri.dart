import 'dart:convert';
import 'package:http/http.dart' as http;

class Chatadri {
  // URL base apuntando a tu backend local
  static const String _baseUrl = 'http://localhost:3000';
  
  static String get _chatUrl => '$_baseUrl/api/chat';

  static Future<String> enviarMensaje(String mensaje, {String? sesionId}) async {
    try {
      final response = await http.post(
        Uri.parse(_chatUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'mensaje': mensaje,
          'sesionId': sesionId ?? 'adri_cliente_${DateTime.now().millisecondsSinceEpoch}',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['respuesta'] ?? data['mensaje'] ?? 'No se recibió respuesta.';
      } else {
        return 'En este momento no pudimos procesar tu solicitud.';
      }
    } catch (e) {
      return 'Error de conexión con el restaurante. Revisa tu servidor.';
    }
  }
}