import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/pedido_cliente_service.dart';
import '../theme/app_theme.dart';
import 'order_delay_input_bar.dart';
import 'order_delay_message.dart';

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
  final List<OrderDelayMessage> _messages = [
    const OrderDelayMessage(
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
      _messages.add(OrderDelayMessage(text: message, isFromUser: true));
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
          const OrderDelayMessage(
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
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showSendError(String message, String detail) {
    if (!mounted) return;
    setState(() {
      _controller.text = message;
      _messages.add(
        OrderDelayMessage(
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
                      OrderDelayMessageBubble(message: _messages[index]),
                ),
              ),
              if (_sending)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: Colors.white12,
                ),
              OrderDelayInputBar(
                controller: _controller,
                sending: _sending,
                onSend: _sendMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
