import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Modelo de un mensaje del chat de reporte de retraso.
class OrderDelayMessage {
  const OrderDelayMessage({
    required this.text,
    required this.isFromUser,
    this.isError = false,
  });

  final String text;
  final bool isFromUser;
  final bool isError;
}

/// Burbuja de mensaje para el chat de reporte de retraso.
class OrderDelayMessageBubble extends StatelessWidget {
  const OrderDelayMessageBubble({super.key, required this.message});

  final OrderDelayMessage message;

  @override
  Widget build(BuildContext context) {
    final color = message.isFromUser
        ? AppColors.primaryDark
        : message.isError
            ? const Color(0xFF5A2424)
            : AppColors.cardDark;

    return Align(
      alignment:
          message.isFromUser ? Alignment.centerRight : Alignment.centerLeft,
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
