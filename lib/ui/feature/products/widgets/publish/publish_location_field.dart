import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/produts/location_option.dart';
import 'package:yecontinuity/l10n/app_localizations.dart';
import 'package:yecontinuity/ui/feature/products/providers/publish_provider.dart';
import 'package:yecontinuity/ui/feature/products/widgets/publish/publish_category_chips.dart';

/// Campo de localização: ao tocar abre uma folha com pesquisa de cidades.
class PublishLocationField extends StatelessWidget {
  const PublishLocationField({
    super.key,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final LocationOption? selected;
  final bool enabled;
  final ValueChanged<LocationOption> onSelected;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<LocationOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _LocationSheet(selectedId: selected?.id),
    );
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final hasValue = selected != null;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? () => _open(context) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasValue ? selected!.name : l10n.publishLocationHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(Icons.expand_more, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationSheet extends ConsumerStatefulWidget {
  const _LocationSheet({required this.selectedId});

  final int? selectedId;

  @override
  ConsumerState<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends ConsumerState<_LocationSheet> {
  String _query = '';

  /// Compara sem maiúsculas nem acentos ("evora" encontra "Évora").
  static String _normalize(String s) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = s.toLowerCase();
    final buf = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      buf.write(i >= 0 ? to[i] : ch);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final locations = ref.watch(publishLocationsProvider);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: false,
                textInputAction: TextInputAction.search,
                maxLength: 60,
                decoration: InputDecoration(
                  hintText: l10n.publishLocationSearch,
                  prefixIcon: const Icon(Icons.search),
                  counterText: '',
                ),
                onChanged: (v) => setState(() => _query = _normalize(v.trim())),
              ),
            ),
            Expanded(
              child: locations.when(
                skipLoadingOnRefresh: false,
                loading: () => const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
                error: (_, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: PublishRetryRow(
                    onRetry: () => ref.invalidate(publishLocationsProvider),
                  ),
                ),
                data: (items) {
                  final filtered = _query.isEmpty
                      ? items
                      : items
                            .where((c) => _normalize(c.name).contains(_query))
                            .toList();
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.publishLocationEmpty,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: filtered.length,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemBuilder: (context, i) {
                      final city = filtered[i];
                      final isSelected = city.id == widget.selectedId;
                      return ListTile(
                        leading: Icon(
                          Icons.location_city_outlined,
                          color: isSelected
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        title: Text(
                          city.name,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                        subtitle: city.country.isEmpty
                            ? null
                            : Text(city.country),
                        trailing: isSelected
                            ? Icon(Icons.check_circle, color: scheme.primary)
                            : null,
                        onTap: () => Navigator.of(context).pop(city),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
