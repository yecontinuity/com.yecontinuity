import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/l10n/app_localizations.dart';
import 'package:yecontinuity/ui/feature/products/providers/publish_provider.dart';

/// Categorias em chips. Os nomes aparecem tal como vêm da API.
class PublishCategoryChips extends ConsumerWidget {
  const PublishCategoryChips({
    super.key,
    required this.selectedId,
    required this.enabled,
    required this.onSelected,
  });

  final int? selectedId;
  final bool enabled;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final categories = ref.watch(publishCategoriesProvider);

    return categories.when(
      skipLoadingOnRefresh: false,
      loading: () => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final w in const [88.0, 120.0, 72.0, 104.0, 96.0])
            Container(
              width: w,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
      error: (_, _) => PublishRetryRow(
        onRetry: () => ref.invalidate(publishCategoriesProvider),
      ),
      data: (items) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in items)
            ChoiceChip(
              label: Text(c.name),
              selected: c.id == selectedId,
              showCheckmark: false,
              selectedColor: scheme.primary,
              labelStyle: TextStyle(
                color: c.id == selectedId ? scheme.onPrimary : scheme.onSurface,
                fontWeight: c.id == selectedId
                    ? FontWeight.w600
                    : FontWeight.w500,
              ),
              onSelected: enabled ? (_) => onSelected(c.id) : null,
            ),
        ],
      ),
    );
  }
}

/// Mensagem genérica de erro com botão "Tentar novamente".
class PublishRetryRow extends StatelessWidget {
  const PublishRetryRow({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Icon(Icons.error_outline, size: 20, color: scheme.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.publishLoadError,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.publishRetry)),
      ],
    );
  }
}
