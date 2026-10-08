import 'package:flutter/material.dart';
import 'package:frontend/services/chatadri.dart'; // Asegúrate de importar el archivo donde está la clase Chatadri

class ChatBox extends StatefulWidget {
  const ChatBox({super.key});

  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Lista local para gestionar los mensajes de la conversación
  final List<Map<String, dynamic>> _mensajes = [
    {
      'texto': '¡Hola! Bienvenid@ al Rincón de Adri. ¿En qué te puedo ayudar hoy?',
      'isUser': false,
    },
  ];

  bool _cargando = false;

  Future<void> _enviarMensaje() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) return;

    // 1. Agregar el mensaje del usuario al chat
    setState(() {
      _mensajes.add({'texto': texto, 'isUser': true});
      _cargando = true;
    });

    _controller.clear();
    _hacerScrollAlFinal();

    // 2. Llamar a la API del Backend (Node.js/Groq)
    try {
      final respuestaBot = await Chatadri.enviarMensaje(texto);

      if (mounted) {
        setState(() {
          _mensajes.add({'texto': respuestaBot, 'isUser': false});
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _mensajes.add({
            'texto': 'Ocurrió un problema de conexión al procesar tu solicitud.',
            'isUser': false,
          });
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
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
        centerTitle: false,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFF2A2A2A),
              backgroundImage: AssetImage('assets/images/avatarchatBox.jpg'),
            ),
            SizedBox(width: 10),
            Text(
              'Rincón de Adri',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Área del chat
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _mensajes.length + (_cargando ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _mensajes.length && _cargando) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFB81418),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Adri está escribiendo...',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _mensajes[index];
                return _MessageBubble(
                  text: msg['texto'],
                  isUser: msg['isUser'],
                );
              },
            ),
          ),

          // Campo de entrada y botón enviar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xFF1E1E1E),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _enviarMensaje(),
                    decoration: InputDecoration(
                      hintText: 'Escribe tu mensaje...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF2A2A2A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: const Color(0xFFB81418),
                  onPressed: _cargando ? null : _enviarMensaje,
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Componente para pintar los globos de diálogo (Message Bubbles)
class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _MessageBubble({
    required this.text,
    required this.isUser,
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
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }
}