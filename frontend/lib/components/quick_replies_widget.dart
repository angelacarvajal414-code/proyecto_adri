import 'package:flutter/material.dart';

import '../services/chatadri.dart';

class QuickRepliesWidget extends StatelessWidget {
  const QuickRepliesWidget({
    super.key,
    required this.options,
    required this.onOptionSelected,
    this.enabled = true,
  });

  final List<ChatQuickReply> options;
  final void Function(String label, String payload) onOptionSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options
            .map(
              (option) => OutlinedButton.icon(
                onPressed: enabled
                    ? () => onOptionSelected(option.label, option.payload)
                    : null,
                icon: Text(option.icon),
                label: Text(option.label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
