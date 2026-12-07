import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_avatar.dart';

/// Uma mensagem: balão + bolinha com as iniciais de quem a enviou.
///
/// As minhas ficam à direita (teal), as da outra pessoa à esquerda (neutro).
/// Mensagens seguidas da mesma pessoa formam um grupo: a bolinha e a hora
/// só aparecem na última do grupo.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isOwn,
    required this.senderName,
    required this.isFirstInGroup,
    required this.isLastInGroup,
  });

  final ChatMessage message;
  final bool isOwn;

  /// Nome usado nas iniciais da bolinha.
  final String senderName;
  final bool isFirstInGroup;
  final bool isLastInGroup;

  static const _avatarSize = 28.0;

  @override
  Widget build(BuildContext context) {
    final avatar = isLastInGroup
        ? ChatAvatar(name: senderName, size: _avatarSize)
        : const SizedBox(width: _avatarSize);

    final bubble = Flexible(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.72,
        ),
        child: _Bubble(
          message: message,
          isOwn: isOwn,
          isFirstInGroup: isFirstInGroup,
          isLastInGroup: isLastInGroup,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: isFirstInGroup ? 12 : 3),
      child: Row(
        mainAxisAlignment: isOwn
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: isOwn
            ? [bubble, const SizedBox(width: 8), avatar]
            : [avatar, const SizedBox(width: 8), bubble],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.isOwn,
    required this.isFirstInGroup,
    required this.isLastInGroup,
  });

  final ChatMessage message;
  final bool isOwn;
  final bool isFirstInGroup;
  final bool isLastInGroup;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isOwn ? colors.primary : colors.surfaceContainerHigh;
    final foreground = isOwn ? colors.onPrimary : colors.onSurface;
    final muted = foreground.withValues(alpha: isOwn ? 0.75 : 0.55);

    // Cantos arredondados; o canto do lado da bolinha fica mais fechado
    // nas mensagens do meio do grupo e na última (efeito "cauda").
    const big = Radius.circular(20);
    const small = Radius.circular(6);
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

    final time = timeOf(message.sentAt);
    final showFooter = isLastInGroup && (time != null || isOwn);

    return GestureDetector(
      onLongPress: () => _copy(context),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(color: background, borderRadius: radius),
        // Estilo WhatsApp: a hora e o ✓ ficam no canto inferior direito,
        // na mesma linha da última linha do texto quando há espaço.
        // Truque: um espaço invisível do tamanho do rodapé no fim do texto
        // reserva o lugar; o rodapé é desenhado por cima nesse canto.
        child: Stack(
          children: [
            Text.rich(
              TextSpan(
                children: [
                  // Mensagens enviadas pela web trazem um "\n" no fim (o Enter
                  // insere a linha antes de enviar). Sem o trim, o balão fica
                  // com uma linha vazia em baixo.
                  TextSpan(text: message.content.trim()),
                  if (showFooter)
                    WidgetSpan(
                      child: SizedBox(
                        width: _footerWidth(hasTime: time != null),
                        height: 1,
                      ),
                    ),
                ],
              ),
              style: TextStyle(fontSize: 15, height: 1.35, color: foreground),
            ),
            if (showFooter)
              Positioned(
                right: 0,
                bottom: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (time != null)
                      Text(time, style: TextStyle(fontSize: 11, color: muted)),
                    if (isOwn) ...[
                      if (time != null) const SizedBox(width: 3),
                      Icon(
                        message.isRead
                            ? Icons.done_all_rounded
                            : Icons.done_rounded,
                        size: 15,
                        color: muted,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Largura reservada no fim do texto para a hora e o ✓ (+ uma folga).
  double _footerWidth({required bool hasTime}) {
    var width = 4.0; // folga entre o texto e o rodapé
    if (hasTime) width += 32; // "14:05"
    if (isOwn) width += hasTime ? 18 : 15; // ✓ (+ espaço)
    return width;
  }

  void _copy(BuildContext context) {
    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Mensagem copiada')));
  }
}

/// Hora da mensagem ("14:05"), só quando o `sentAt` vem em ISO.
/// Se vier já formatado ("há 5 meses"), devolve `null`: essa informação
/// aparece no separador de data.
String? timeOf(String sentAt) {
  final date = DateTime.tryParse(sentAt);
  if (date == null) return null;
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}

/// Texto do separador de data entre mensagens.
///
/// ISO → "Hoje", "Ontem" ou "12 set 2026". Já formatado → tal como vem
/// ("há 5 meses").
String dayLabelOf(String sentAt) {
  final date = DateTime.tryParse(sentAt);
  if (date == null) return sentAt;

  final local = date.toLocal();
  final today = DateUtils.dateOnly(DateTime.now());
  final day = DateUtils.dateOnly(local);
  final diff = today.difference(day).inDays;

  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Ontem';

  const months = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];
  final month = months[local.month - 1];
  return local.year == today.year
      ? '${local.day} $month'
      : '${local.day} $month ${local.year}';
}

/// Separador centrado com a data ("Hoje", "há 5 meses", …).
class DaySeparator extends StatelessWidget {
  const DaySeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
