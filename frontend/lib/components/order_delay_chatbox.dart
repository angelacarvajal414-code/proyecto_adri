import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/pedido_cliente_service.dart';
import '../theme/app_theme.dart';

class OrderDelayChatbox extends StatefulWidget {
  const OrderDelayChatbox({
    super.key,
    required this.orderId,
    required this.userId,
  });

  final Object orderId;
  final Object userId;

  @override
  State<OrderDelayChatbox> createState() => _OrderDelayChatboxState();
}

class _OrderDelayChatboxState extends State<OrderDelayChatbox> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
          'Hola. Cuéntanos qué ocurre con tu pedido y avisaremos al administrador.',
      isFromUser: false,
    ),
  ];
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _sending) return;

    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(text: message, isFromUser: true));
      _sending = true;
    });
    _scrollToLatest();

    try {
      await PedidoClienteService.reportarRetraso(
        orderId: widget.orderId,
        userId: widget.userId,
        message: message,
      );
      if (!mounted) return;
      setState(() {
        _messages.add(
          const _ChatMessage(
            text:
                'Tu mensaje ha sido notificado al administrador vía WhatsApp. '
                'Se pondrán en contacto contigo pronto.',
            isFromUser: false,
          ),
        );
      });
      _scrollToLatest();
    } on ApiException catch (error) {
      _showSendError(message, error.message);
    } on TimeoutException {
      _showSendError(
        message,
        'Se agotó el tiempo de espera. Inténtalo de nuevo.',
      );
    } catch (error) {
      _showSendError(message, 'No se pudo enviar el mensaje: $error');
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  void _showSendError(String message, String detail) {
    if (!mounted) return;
    setState(() {
      _controller.text = message;
      _messages.add(
        _ChatMessage(
          text: 'No se pudo enviar el mensaje. $detail',
          isFromUser: false,
          isError: true,
        ),
      );
    });
    _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
        child: SizedBox(
          height:
              (mediaQuery.size.height - mediaQuery.viewInsets.bottom) * 0.82,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'REPORTE DE RETRASO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.white12),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) =>
                      _MessageBubble(message: _messages[index]),
                ),
              ),
              if (_sending)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: Colors.white12,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        enabled: !_sending,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'Escribe tu mensaje...',
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0xFF1E1E1E),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Enviar',
                      onPressed: _sending ? null : _sendMessage,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      icon: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isFromUser,
    this.isError = false,
  });

  final String text;
  final bool isFromUser;
  final bool isError;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final color = message.isFromUser
        ? AppColors.primaryDark
        : message.isError
        ? const Color(0xFF5A2424)
        : AppColors.cardDark;

    return Align(
      alignment: message.isFromUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: message.isFromUser ? null : Border.all(color: Colors.white10),
        ),
        child: Text(
          message.text,
          style: const TextStyle(color: Colors.white, height: 1.35),
        ),
      ),
    );
  }
}
