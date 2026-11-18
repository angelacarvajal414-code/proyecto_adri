import 'package:flutter/material.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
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
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rincón de Adri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Soporte activo',
                style: TextStyle(fontSize: 12, color: Color(0xFF4CAF50)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
