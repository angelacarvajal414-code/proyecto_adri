import 'api_service.dart';

class Chatadri {
  static Future<String> enviarMensaje(String texto, {String? sesionId}) async {
    try {
      final response = await ApiService.post(ApiRoutes.chat, {
        'mensaje': texto,
        if (sesionId != null) 'sesionId': sesionId,
      });
      return response['respuesta']?.toString() ??
          response['mensaje']?.toString() ??
          response['reply']?.toString() ??
          'No pude procesar tu mensaje.';
    } on ApiException catch (e) {
      return 'Error: ${e.message}';
    } catch (_) {
      return 'Ocurrió un problema de conexión al procesar tu solicitud.';
    }
  }
}
