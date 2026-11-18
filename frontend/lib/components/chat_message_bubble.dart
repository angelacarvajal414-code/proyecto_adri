import 'package:flutter/material.dart';

import '../services/chatadri.dart';
import 'quick_replies_widget.dart';
import 'whatsapp_contact_button.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.showWhatsappButton = false,
    this.whatsappUrl,
    this.quickReplies = const [],
    this.onQuickReplySelected,
    this.quickRepliesEnabled = true,
  });

  final String text;
  final bool isUser;
  final bool showWhatsappButton;
  final String? whatsappUrl;
  final List<ChatQuickReply> quickReplies;
  final void Function(String label, String payload)? onQuickReplySelected;
  final bool quickRepliesEnabled;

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
                onOptionSelected: onQuickReplySelected ?? (_, __) {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}
