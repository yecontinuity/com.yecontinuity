import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Caixa de texto em forma de pílula + botão redondo de enviar.
///
/// Como na web, o Enter faz mudança de linha; envia-se pelo botão.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend, required this.enabled});

  final Future<void> Function(String text) onSend;

  /// `false` enquanto o SignalR não está ligado.
  final bool enabled;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  bool _sending = false;

  bool get _canSend =>
      widget.enabled && !_sending && _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_canSend) return;
    final text = _controller.text;

    setState(() => _sending = true);
    try {
      await widget.onSend(text);
      _controller.clear();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível enviar. Tenta novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(26)),
      borderSide: BorderSide.none,
    );

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colors.surfaceContainerHigh,
                    hintText: widget.enabled
                        ? 'Escreve uma mensagem…'
                        : 'A ligar…',
                    hintStyle: TextStyle(color: colors.onSurfaceVariant),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _SendButton(
                enabled: _canSend,
                sending: _sending,
                onPressed: _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.enabled,
    required this.sending,
    required this.onPressed,
  });

  final bool enabled;
  final bool sending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: enabled ? colors.primary : colors.surfaceContainerHighest,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Center(
            child: sending
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator.adaptive(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(colors.onPrimary),
                    ),
                  )
                // Avião de papel inclinado para cima (45°), como nas
                // referências. O ligeiro deslocamento compensa a inclinação
                // para o ícone parecer centrado no círculo.
                : Transform.translate(
                    offset: const Offset(2, -1),
                    child: Transform.rotate(
                      angle: -math.pi / 4,
                      child: Icon(
                        Icons.send_rounded,
                        size: 22,
                        semanticLabel: 'Enviar',
                        color: enabled
                            ? colors.onPrimary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
