import 'api_service.dart';
import 'session_service.dart';

class Chatadri {
  static Future<ChatReply> enviarMensaje(
    String texto, {
    String? sesionId,
    Object? usuarioId,
  }) async {
    final request = <String, dynamic>{'mensaje': texto};
    final resolvedUserId = usuarioId ?? SessionService.instancia.userId;
    if (sesionId != null) request['sesionId'] = sesionId;
    if (resolvedUserId != null) request['usuarioId'] = resolvedUserId;
    final response = await ApiService.post(ApiRoutes.chat, request);
    return ChatReply(
      texto:
          response['respuesta']?.toString() ??
          response['mensaje']?.toString() ??
          response['reply']?.toString() ??
          'No pude procesar tu mensaje.',
      sesionId: response['sesionId']?.toString(),
      showWhatsappButton: response['showWhatsappButton'] == true,
      whatsappUrl: response['whatsappUrl']?.toString(),
    );
  }
}

class ChatReply {
  const ChatReply({
    required this.texto,
    this.sesionId,
    this.showWhatsappButton = false,
    this.whatsappUrl,
  });

  final String texto;
  final String? sesionId;
  final bool showWhatsappButton;
  final String? whatsappUrl;
}
