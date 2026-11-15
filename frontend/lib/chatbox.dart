import 'package:flutter/material.dart';

import 'services/api_service.dart';
import 'services/chatadri.dart';
import 'services/pedido_cliente_service.dart';
import 'services/session_service.dart';
import 'components/whatsapp_contact_button.dart';
import 'components/quick_replies_widget.dart';

class ChatBox extends StatefulWidget {
  const ChatBox({super.key, this.idPedido, this.usuarioId});

  final String? idPedido;
  final Object? usuarioId;

  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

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
            ? '¡Hola! Soy Adri, la asistente virtual de El Rincón de Adri. Veo que consultas por el pedido #${widget.idPedido}. ¿En qué puedo ayudarte con mucho gusto?'
            : '¡Hola! Soy Adri, la asistente virtual de El Rincón de Adri. Con mucho gusto te ayudo con nuestro menú y servicios. ¿Qué te gustaría consultar?',
        'isUser': false,
        if (widget.idPedido == null)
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
  }

  Future<void> _enviarMensaje([
    String? textoPersonalizado,
    String? payload,
  ]) async {
    final texto = textoPersonalizado ?? _controller.text.trim();
    if (texto.isEmpty || _cargando) return;

    setState(() {
      _mensajes.add({'texto': texto, 'isUser': true});
      _cargando = true;
    });

    if (textoPersonalizado == null) _controller.clear();
    _hacerScrollAlFinal();

    try {
      final respuestaBot = await Chatadri.enviarMensaje(
        payload ?? texto,
        sesionId: _sesionId,
        usuarioId: widget.usuarioId,
      );

      if (!mounted) return;
      setState(() {
        _sesionId = respuestaBot.sesionId ?? _sesionId;
        _mensajes.add({
          'texto': respuestaBot.texto,
          'isUser': false,
          'showWhatsappButton': respuestaBot.showWhatsappButton,
          'whatsappUrl': respuestaBot.whatsappUrl,
          'quickReplies': respuestaBot.quickReplies,
        });
      });
      _hacerScrollAlFinal();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _mensajes.add({'texto': error.message, 'isUser': false});
      });
      _hacerScrollAlFinal();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensajes.add({
          'texto':
              'No se pudo conectar con el chat. Revisa tu conexión e inténtalo de nuevo.',
          'isUser': false,
        });
      });
      _hacerScrollAlFinal();
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _reportarRetraso() async {
    if (_cargando) return;

    final orderId = widget.idPedido?.trim();
    final userId = SessionService.instancia.userId;
    if (orderId == null || orderId.isEmpty || userId == null) {
      setState(() {
        _mensajes.add({
          'texto':
              'Inicia sesión y selecciona un pedido válido para reportar el retraso.',
          'isUser': false,
        });
      });
      _hacerScrollAlFinal();
      return;
    }

    const reason = 'Mi pedido está tardando más de lo esperado.';
    setState(() {
      _mensajes.add({
        'texto': 'Quiero reportar un retraso en mi pedido #$orderId.',
        'isUser': true,
      });
      _cargando = true;
      _reportandoRetraso = true;
    });
    _hacerScrollAlFinal();

    try {
      await PedidoClienteService.reportarRetraso(
        orderId: orderId,
        userId: userId,
        message: reason,
      );
      if (!mounted) return;
      setState(() {
        _mensajes.add({
          'texto':
              'Tu retraso fue notificado al administrador vía WhatsApp. Se pondrán en contacto contigo pronto.',
          'isUser': false,
        });
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _mensajes.add({
          'texto': 'No se pudo enviar el reporte: ${error.message}',
          'isUser': false,
        });
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensajes.add({
          'texto':
              'No se pudo enviar el reporte. Revisa tu conexión e inténtalo de nuevo.',
          'isUser': false,
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
          _reportandoRetraso = false;
        });
        _hacerScrollAlFinal();
      }
    }
  }

  void _hacerScrollAlFinal() {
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
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Stack(
              children: [
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xFF2A2A2A),
                  backgroundImage: AssetImage(
                    'assets/imagenes/avatarchatBox.jpg',
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF1E1E1E),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rincón de Adri',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Soporte activo',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4CAF50)),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.idPedido != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFF1E1E1E).withValues(alpha: 0.5),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '¿Tu pedido presenta retraso?',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: _cargando ? null : _reportarRetraso,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 20),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Reportar retraso',
                      style: TextStyle(
                        color: Color(0xFFB81418),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _mensajes.length + (_cargando ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _mensajes.length && _cargando) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFB81418),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _reportandoRetraso
                                ? 'Enviando reporte...'
                                : 'Adri está escribiendo...',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _mensajes[index];
                return _MessageBubble(
                  text: msg['texto'] as String,
                  isUser: msg['isUser'] as bool,
                  showWhatsappButton: msg['showWhatsappButton'] == true,
                  whatsappUrl: msg['whatsappUrl'] as String?,
                  quickReplies:
                      (msg['quickReplies'] as List<ChatQuickReply>?) ??
                      const [],
                  onQuickReplySelected: (label, payload) =>
                      _enviarMensaje(label, payload),
                  quickRepliesEnabled: !_cargando,
                );
              },
            ),
          ),

          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: const Color(0xFF1E1E1E),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_cargando,
                      style: const TextStyle(color: Colors.white),
                      textInputAction: TextInputAction.newline,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Escribe tu mensaje...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF2A2A2A),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Enviar mensaje',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFB81418),
                      disabledBackgroundColor: Colors.grey,
                    ),
                    onPressed: _cargando ? null : _enviarMensaje,
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final bool showWhatsappButton;
  final String? whatsappUrl;
  final List<ChatQuickReply> quickReplies;
  final void Function(String label, String payload)? onQuickReplySelected;
  final bool quickRepliesEnabled;

  const _MessageBubble({
    required this.text,
    required this.isUser,
    this.showWhatsappButton = false,
    this.whatsappUrl,
    this.quickReplies = const [],
    this.onQuickReplySelected,
    this.quickRepliesEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFB81418) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 14),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            if (!isUser && showWhatsappButton && whatsappUrl != null) ...[
              const SizedBox(height: 10),
              WhatsappContactButton(url: whatsappUrl!),
            ],
            if (!isUser && quickReplies.isNotEmpty) ...[
              const SizedBox(height: 8),
              QuickRepliesWidget(
                options: quickReplies,
                enabled: quickRepliesEnabled,
                onOptionSelected: onQuickReplySelected ?? (_, _) {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}
