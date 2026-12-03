import 'package:material_ui/material_ui.dart';

/// Esqueleto das mensagens enquanto a conversa carrega.
class ChatMessagesSkeleton extends StatelessWidget {
  const ChatMessagesSkeleton({super.key});

  static const _widths = [0.55, 0.4, 0.65, 0.3, 0.5, 0.45, 0.6, 0.35];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    final width = MediaQuery.sizeOf(context).width;

    return ListView.builder(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: _widths.length,
      itemBuilder: (_, index) => Align(
        alignment: index.isEven ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          width: width * _widths[index],
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
