import 'package:flutter/material.dart';

import '../chatbox.dart';

class ChatFloatingButton extends StatelessWidget {
  const ChatFloatingButton({super.key, this.usuarioId});

  final Object? usuarioId;

  void _abrirChat(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatBox(usuarioId: usuarioId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 82,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white24),
              ),
              child: const Text(
                'NUEVO MENSAJE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 0,
            child: FloatingActionButton(
              heroTag: 'menu-chat-floating-button',
              tooltip: 'Abrir chat de soporte',
              backgroundColor: const Color(0xFFB81418),
              onPressed: () => _abrirChat(context),
              child: const CircleAvatar(
                radius: 28,
                backgroundColor: Color(0xFF2A2A2A),
                backgroundImage: AssetImage(
                  'assets/imagenes/avatarchatBox.jpg',
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                width: 56,
                height: 56,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFB81418),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
