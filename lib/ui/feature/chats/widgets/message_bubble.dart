import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';

/// Balão de uma mensagem. As minhas ficam à direita (teal),
/// as da outra pessoa à esquerda (neutro).
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isOwn,
    required this.isFirstInGroup,
    required this.showTime,
  });

  final ChatMessage message;
  final bool isOwn;

  /// Primeira de uma sequência do mesmo remetente (mais espaço por cima).
  final bool isFirstInGroup;

  /// Mostra a hora só no fim de cada grupo, para não repetir.
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isOwn ? colors.primary : colors.surfaceContainerHigh;
    final foreground = isOwn ? colors.onPrimary : colors.onSurface;

    const big = Radius.circular(18);
    const small = Radius.circular(4);
    final radius = isOwn
        ? BorderRadius.only(
            topLeft: big,
            bottomLeft: big,
            topRight: isFirstInGroup ? big : small,
            bottomRight: small,
          )
        : BorderRadius.only(
            topRight: big,
            bottomRight: big,
            topLeft: isFirstInGroup ? big : small,
            bottomLeft: small,
          );

    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: GestureDetector(
          onLongPress: () => _copy(context),
          child: Container(
            margin: EdgeInsets.only(top: isFirstInGroup ? 10 : 2),
            padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
            decoration: BoxDecoration(color: background, borderRadius: radius),
            child: Column(
              crossAxisAlignment: isOwn
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.content,
                  style: TextStyle(fontSize: 15, height: 1.3, color: foreground),
                ),
                if (showTime && message.sentAt.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    formatSentAt(message.sentAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: foreground.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _copy(BuildContext context) {
    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Mensagem copiada')));
  }
}

/// A API envia o `sentAt` já formatado ("há um ano"): mostra tal como vem.
/// Se vier em ISO (mensagens novas pelo SignalR), mostra "14:05" se for de
/// hoje, ou "03/12 14:05" se for de outro dia.
String formatSentAt(String raw) {
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;

  final local = date.toLocal();
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final time = '${two(local.hour)}:${two(local.minute)}';

  final isToday =
      local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;

  return isToday ? time : '${two(local.day)}/${two(local.month)} $time';
}
