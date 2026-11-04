import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/chatadri.dart';
import 'chatborbuja.dart';
import 'chatinputfield.dart';
import 'chathearden.dart';
import 'quick_replies_widget.dart';

class ChatAdriModal extends StatefulWidget {
  const ChatAdriModal({super.key});

  @override
  State<ChatAdriModal> createState() => _ChatAdriModalState();
}

class _ChatAdriModalState extends State<ChatAdriModal> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _sesionId;
  final List<Map<String, dynamic>> _mensajes = [
    {
      'role': 'bot',
      'text':
          '¡Hola! Bienvenido al restaurante Rincón de Adri. ¿Qué plato o especialidad se te antoja conocer hoy?',
      'quickReplies': const [
        ChatQuickReply(
          label: 'Menú del día',
          icon: '🍽️',
          payload: 'VER_MENU_DIA',
        ),
        ChatQuickReply(
          label: 'Comunicación con el administrador',
          icon: '📞',
          payload: 'HABLAR_CON_ADMINISTRADOR',
        ),
      ],
    },
  ];
  bool _cargando = false;

  void _enviarMensaje([String? textoVisible, String? payload]) async {
    final texto = textoVisible ?? _controller.text.trim();
    if (texto.isEmpty || _cargando) return;

    if (textoVisible == null) _controller.clear();
    setState(() {
      _mensajes.add({'role': 'user', 'text': texto});
      _cargando = true;
    });

    _scrollHaciaAbajo();

    String respuesta;
    var showWhatsappButton = false;
    String? whatsappUrl;
    var quickReplies = const <ChatQuickReply>[];
    try {
      final chatReply = await Chatadri.enviarMensaje(
        payload ?? texto,
        sesionId: _sesionId,
      );
      respuesta = chatReply.texto;
      _sesionId = chatReply.sesionId ?? _sesionId;
      showWhatsappButton = chatReply.showWhatsappButton;
      whatsappUrl = chatReply.whatsappUrl;
      quickReplies = chatReply.quickReplies;
    } on ApiException catch (error) {
      respuesta = error.message;
    } catch (_) {
      respuesta =
          'No se pudo conectar con el chat. Revisa tu conexión e inténtalo de nuevo.';
    }

    if (mounted) {
      setState(() {
        _mensajes.add({
          'role': 'bot',
          'text': respuesta,
          'showWhatsappButton': showWhatsappButton,
          'whatsappUrl': whatsappUrl,
          'quickReplies': quickReplies,
        });
        _cargando = false;
      });
      _scrollHaciaAbajo();
    }
  }

  void _scrollHaciaAbajo() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const ChatHeader(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _mensajes.length,
              itemBuilder: (context, index) {
                final item = _mensajes[index];
                final esUsuario = item['role'] == 'user';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ChatBurbuja(
                      texto: item['text']!,
                      esUsuario: esUsuario,
                      mostrarBotonWhatsapp: item['showWhatsappButton'] == true,
                      urlWhatsapp: item['whatsappUrl'] as String?,
                    ),
                    if (!esUsuario &&
                        (item['quickReplies'] as List<ChatQuickReply>?)
                                ?.isNotEmpty ==
                            true)
                      QuickRepliesWidget(
                        options: item['quickReplies'] as List<ChatQuickReply>,
                        enabled: !_cargando,
                        onOptionSelected: (label, payload) =>
                            _enviarMensaje(label, payload),
                      ),
                  ],
                );
              },
            ),
          ),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFB81418),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'El asesor está respondiendo...',
                    style: TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                ],
              ),
            ),
          ChatInputField(
            controller: _controller,
            cargando: _cargando,
            onEnviar: _enviarMensaje,
          ),
        ],
      ),
    );
  }
}
