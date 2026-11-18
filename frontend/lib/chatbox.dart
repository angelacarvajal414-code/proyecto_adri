import 'package:flutter/material.dart';

import 'components/chat_app_bar.dart';
import 'components/chat_input_bar.dart';
import 'components/chat_message_bubble.dart';
import 'components/chat_retraso_banner.dart';
import 'services/api_service.dart';
import 'services/chatadri.dart';
import 'services/chat_retraso_service.dart';

class ChatBox extends StatefulWidget {
  const ChatBox({super.key, this.idPedido, this.usuarioId});
  final String? idPedido;
  final Object? usuarioId;
  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late final List<Map<String, dynamic>> _mensajes;
  String? _sesionId;
  bool _cargando = false;
  bool _reportandoRetraso = false;

  @override
  void initState() {
    super.initState();
    _mensajes = [
      {
        'texto': widget.idPedido != null
            ? '¡Hola! Soy Adri. Consultas el pedido #${widget.idPedido}. ¿En qué ayudo?'
            : '¡Hola! Soy Adri, asistente de El Rincón de Adri. ¿Qué necesitas?',
        'isUser': false,
        if (widget.idPedido == null)
          'quickReplies': const [
            ChatQuickReply(
              label: 'Menú del día',
              icon: '🍽️',
              payload: 'VER_MENU_DIA',
            ),
            ChatQuickReply(
              label: 'Hablar con administrador',
              icon: '📞',
              payload: 'HABLAR_CON_ADMINISTRADOR',
            ),
          ],
      },
    ];
  }

  void _scrollEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviar([String? texto, String? payload]) async {
    final t = texto ?? _controller.text.trim();
    if (t.isEmpty || _cargando) return;
    setState(() {
      _mensajes.add({'texto': t, 'isUser': true});
      _cargando = true;
    });
    if (texto == null) _controller.clear();
    _scrollEnd();
    try {
      final bot = await Chatadri.enviarMensaje(
        payload ?? t,
        sesionId: _sesionId,
        usuarioId: widget.usuarioId,
      );
      if (!mounted) return;
      setState(() {
        _sesionId = bot.sesionId ?? _sesionId;
        _mensajes.add({
          'texto': bot.texto,
          'isUser': false,
          'showWhatsappButton': bot.showWhatsappButton,
          'whatsappUrl': bot.whatsappUrl,
          'quickReplies': bot.quickReplies,
        });
      });
      _scrollEnd();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _mensajes.add({'texto': e.message, 'isUser': false}));
      _scrollEnd();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensajes.add({
          'texto': 'No se pudo conectar con el chat. Revisa tu red.',
          'isUser': false,
        });
      });
      _scrollEnd();
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _reportarRetraso() async {
    if (_cargando) return;
    final id = widget.idPedido?.trim() ?? '';
    setState(() {
      if (id.isNotEmpty) {
        _mensajes.add({
          'texto': 'Quiero reportar un retraso en mi pedido #$id.',
          'isUser': true,
        });
      }
      _cargando = true;
      _reportandoRetraso = true;
    });
    _scrollEnd();
    final msg = await ChatRetrasoService.reportar(widget.idPedido);
    if (!mounted) return;
    setState(() {
      _mensajes.add({'texto': msg, 'isUser': false});
      _cargando = false;
      _reportandoRetraso = false;
    });
    _scrollEnd();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: const ChatAppBar(),
      body: Column(
        children: [
          if (widget.idPedido != null)
            ChatRetrasoBanner(
              enabled: !_cargando,
              onReport: _reportarRetraso,
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _mensajes.length + (_cargando ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _mensajes.length && _cargando) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      _reportandoRetraso
                          ? 'Enviando reporte...'
                          : 'Adri está escribiendo...',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }
                final msg = _mensajes[index];
                return ChatMessageBubble(
                  text: msg['texto'] as String,
                  isUser: msg['isUser'] as bool,
                  showWhatsappButton: msg['showWhatsappButton'] == true,
                  whatsappUrl: msg['whatsappUrl'] as String?,
                  quickReplies:
                      (msg['quickReplies'] as List<ChatQuickReply>?) ??
                          const [],
                  onQuickReplySelected: (l, p) => _enviar(l, p),
                  quickRepliesEnabled: !_cargando,
                );
              },
            ),
          ),
          ChatInputBar(
            controller: _controller,
            enabled: !_cargando,
            onSend: () => _enviar(),
          ),
        ],
      ),
    );
  }
}
