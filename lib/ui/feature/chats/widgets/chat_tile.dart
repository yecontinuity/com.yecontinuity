import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/chats/chat.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_avatar.dart';

/// Uma linha da lista de conversas.
class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.chat,
    required this.myUserId,
    required this.onTap,
  });

  final Chat chat;
  final String? myUserId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final unread = chat.isUnreadFor(myUserId);
    final sentByMe = chat.lastSenderId == myUserId;

    // Mensagens com várias linhas ficam numa só na pré-visualização.
    final preview = chat.lastContent.replaceAll(RegExp(r'\s+'), ' ').trim();

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            ChatAvatar(
              name: chat.chatWith,
              // Para já só iniciais. Para mostrar fotos: chat.hasImage ? chat.imageUrl : null
              imageUrl: null,
              isOnline: chat.isOnline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.chatWith,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        chat.updatedAt,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: unread
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: unread
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (sentByMe)
                                TextSpan(
                                  text: 'Tu: ',
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              TextSpan(text: preview),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: unread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: unread
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Badge(smallSize: 10, backgroundColor: colors.primary),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
