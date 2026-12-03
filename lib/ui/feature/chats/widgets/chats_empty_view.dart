import 'package:material_ui/material_ui.dart';

/// Mostrado quando não há conversas (ou nenhuma bate com a pesquisa/filtro).
class ChatsEmptyView extends StatelessWidget {
  const ChatsEmptyView({super.key, required this.isFiltering});

  /// `true` quando há pesquisa ou filtro ativo.
  final bool isFiltering;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltering
                  ? Icons.search_off_rounded
                  : Icons.chat_bubble_outline_rounded,
              size: 40,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isFiltering
                ? 'Nenhuma conversa encontrada'
                : 'Ainda não tens conversas',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isFiltering
                ? 'Experimenta outro nome ou outro filtro.'
                : 'Quando falares com alguém sobre um artigo, a conversa aparece aqui.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
