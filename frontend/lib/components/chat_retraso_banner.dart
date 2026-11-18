import 'package:flutter/material.dart';

class ChatRetrasoBanner extends StatelessWidget {
  const ChatRetrasoBanner({
    super.key,
    required this.enabled,
    required this.onReport,
  });

  final bool enabled;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            onPressed: enabled ? onReport : null,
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
    );
  }
}
