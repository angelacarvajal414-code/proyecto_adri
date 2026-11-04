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
      quickReplies: (response['quickReplies'] is List)
          ? (response['quickReplies'] as List)
                .whereType<Map>()
                .map(
                  (option) => ChatQuickReply.fromJson(
                    Map<String, dynamic>.from(option),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class ChatReply {
  const ChatReply({
    required this.texto,
    this.sesionId,
    this.showWhatsappButton = false,
    this.whatsappUrl,
    this.quickReplies = const [],
  });

  final String texto;
  final String? sesionId;
  final bool showWhatsappButton;
  final String? whatsappUrl;
  final List<ChatQuickReply> quickReplies;
}

class ChatQuickReply {
  const ChatQuickReply({
    required this.label,
    required this.icon,
    required this.payload,
  });

  factory ChatQuickReply.fromJson(Map<String, dynamic> json) {
    return ChatQuickReply(
      label: json['label']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '',
      payload: json['payload']?.toString() ?? '',
    );
  }

  final String label;
  final String icon;
  final String payload;
}
