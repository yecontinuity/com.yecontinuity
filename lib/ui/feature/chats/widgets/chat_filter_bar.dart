import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chats_provider.dart';

/// Filtros "Todas", "Não lidas" e "Lidas" em forma de pílula.
class ChatFilterBar extends ConsumerWidget {
  const ChatFilterBar({super.key, required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(chatsFilterProvider);

    void select(ChatFilter value) {
      if (value == selected) return;
      HapticFeedback.selectionClick();
      ref.read(chatsFilterProvider.notifier).set(value);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _FilterPill(
            label: 'Todas',
            selected: selected == ChatFilter.all,
            onTap: () => select(ChatFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Não lidas',
            count: unreadCount,
            selected: selected == ChatFilter.unread,
            onTap: () => select(ChatFilter.unread),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Lidas',
            selected: selected == ChatFilter.read,
            onTap: () => select(ChatFilter.read),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimary : colors.onSurfaceVariant;

    return Material(
      color: selected ? colors.primary : colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? colors.onPrimary : colors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.primary : colors.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
