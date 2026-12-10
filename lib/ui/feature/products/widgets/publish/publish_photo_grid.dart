import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/l10n/app_localizations.dart';
import 'package:yecontinuity/ui/feature/products/providers/publish_provider.dart';
import 'package:yecontinuity/ui/feature/products/utils/publish_images.dart';

/// Grelha das fotos do artigo: a primeira tem o selo "Capa", cada foto tem
/// um × para remover e o último quadrado serve para adicionar mais.
class PublishPhotoGrid extends StatelessWidget {
  const PublishPhotoGrid({
    super.key,
    required this.photos,
    required this.isProcessing,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  final List<PublishPhoto> photos;
  final bool isProcessing;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return _EmptyPhotos(
        isProcessing: isProcessing,
        onTap: enabled ? onAdd : null,
      );
    }

    final canAdd = photos.length < PublishImageRules.maxPhotos;
    final tiles = <Widget>[
      for (var i = 0; i < photos.length; i++)
        _PhotoTile(
          key: ValueKey(photos[i].key),
          photo: photos[i],
          isCover: i == 0,
          onRemove: enabled ? () => onRemove(photos[i].key) : null,
        ),
      if (canAdd || isProcessing)
        _AddTile(
          count: photos.length,
          isProcessing: isProcessing,
          onTap: enabled && canAdd ? onAdd : null,
        ),
    ];

    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: tiles,
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photo,
    required this.isCover,
    required this.onRemove,
  });

  final PublishPhoto photo;
  final bool isCover;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(
            photo.bytes,
            fit: BoxFit.cover,
            // Miniatura: descodifica a uma resolução pequena para poupar
            // memória.
            cacheWidth: 360,
            gaplessPlayback: true,
          ),
          if (isCover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.publishCover,
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (onRemove != null)
            Positioned(
              top: 4,
              right: 4,
              child: Semantics(
                button: true,
                label: l10n.publishRemovePhoto,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.count,
    required this.isProcessing,
    required this.onTap,
  });

  final int count;
  final bool isProcessing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: scheme.primary.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: isProcessing
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: scheme.primary),
                    const SizedBox(height: 6),
                    Text(
                      l10n.publishAddPhoto,
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '$count/${PublishImageRules.maxPhotos}',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Estado vazio: um cartão grande e convidativo para a primeira foto.
class _EmptyPhotos extends StatelessWidget {
  const _EmptyPhotos({required this.isProcessing, required this.onTap});

  final bool isProcessing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: scheme.primary.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 170,
          width: double.infinity,
          child: Center(
            child: isProcessing
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator.adaptive(),
                      const SizedBox(height: 12),
                      Text(l10n.publishProcessingPhotos),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_a_photo_outlined,
                            color: scheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.publishPhotosHint(PublishImageRules.maxPhotos),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
