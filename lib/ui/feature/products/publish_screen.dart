import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/l10n/app_localizations.dart';
import 'package:yecontinuity/routing/router.dart';
import 'package:yecontinuity/ui/feature/products/providers/publish_provider.dart';
import 'package:yecontinuity/ui/feature/products/utils/publish_images.dart';
import 'package:yecontinuity/ui/feature/products/widgets/publish/publish_category_chips.dart';
import 'package:yecontinuity/ui/feature/products/widgets/publish/publish_location_field.dart';
import 'package:yecontinuity/ui/feature/products/widgets/publish/publish_photo_grid.dart';
import 'package:yecontinuity/ui/feature/products/widgets/publish/publish_section_label.dart';

/// Ecrã de publicar (doar) um artigo. Baseado em `pages/Products/add.vue`.
class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key});

  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descriptionCtrl;
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _picker = ImagePicker();

  bool _nameTouched = false;
  bool _descriptionTouched = false;

  @override
  void initState() {
    super.initState();
    // O estado vive no provider: ao voltar a este separador o texto mantém-se.
    final form = ref.read(publishFormProvider);
    _nameCtrl = TextEditingController(text: form.name);
    _descriptionCtrl = TextEditingController(text: form.description);
    _nameFocus.addListener(() {
      if (!mounted) return;
      if (!_nameFocus.hasFocus && !_nameTouched) {
        setState(() => _nameTouched = true);
      }
    });
    _descriptionFocus.addListener(() {
      if (!mounted) return;
      if (!_descriptionFocus.hasFocus && !_descriptionTouched) {
        setState(() => _descriptionTouched = true);
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  PublishFormNotifier get _notifier => ref.read(publishFormProvider.notifier);

  void _showSnack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
  }

  void _clearLocalFields() {
    _nameCtrl.clear();
    _descriptionCtrl.clear();
    setState(() {
      _nameTouched = false;
      _descriptionTouched = false;
    });
  }

  // -------------------------------------------------------------------------
  // Fotos
  // -------------------------------------------------------------------------

  Future<void> _addPhotos() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    final remaining = ref.read(publishFormProvider).remainingPhotos;
    if (remaining <= 0) {
      _showSnack(l10n.publishPhotosLimit(PublishImageRules.maxPhotos));
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.publishFromCamera),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.publishFromGallery),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    List<XFile> files;
    try {
      // requestFullMetadata: false -> não pede acesso total à galeria no iOS
      // e evita ler metadados que não precisamos.
      if (source == ImageSource.camera || remaining < 2) {
        final file = await _picker.pickImage(
          source: source,
          requestFullMetadata: false,
        );
        files = file == null ? const [] : [file];
      } else {
        files = await _picker.pickMultiImage(
          limit: remaining,
          requestFullMetadata: false,
        );
      }
    } catch (_) {
      if (mounted) _showSnack(l10n.publishPickerError);
      return;
    }
    if (files.isEmpty || !mounted) return;

    final result = await _notifier.addPhotos(files);
    if (!mounted) return;

    // Um aviso de cada vez, do mais importante para o menos importante.
    if (result.rejectedType > 0) {
      _showSnack(l10n.publishPhotoTypeError);
    } else if (result.rejectedSize > 0) {
      _showSnack(l10n.publishPhotoSizeError);
    } else if (result.rejectedUnreadable > 0) {
      _showSnack(l10n.publishPhotoReadError);
    } else if (result.overLimit > 0) {
      _showSnack(l10n.publishPhotosLimit(PublishImageRules.maxPhotos));
    }
  }

  // -------------------------------------------------------------------------
  // Limpar
  // -------------------------------------------------------------------------

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(l10n.publishClearTitle),
        content: Text(l10n.publishClearMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.publishCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.publishClear),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _notifier.reset();
      _clearLocalFields();
    }
  }

  // -------------------------------------------------------------------------
  // Publicar
  // -------------------------------------------------------------------------

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    final result = await _notifier.submit();
    if (!mounted) return;

    if (result.isSuccess) {
      _clearLocalFields();
      _showSnack(l10n.publishSuccess);
      final id = result.productId;
      if (id != null) ProductDetailsRoute(productId: id).push(context);
      return;
    }

    switch (result.error!) {
      case PublishError.unauthorized:
        // O logout já foi feito; o router leva para o login.
        break;
      case PublishError.invalidForm:
        setState(() {
          _nameTouched = true;
          _descriptionTouched = true;
        });
      case PublishError.invalidData:
        _showSnack(l10n.publishErrorInvalid);
      case PublishError.network:
        _showSnack(l10n.publishErrorNetwork);
      case PublishError.unknown:
        _showSnack(l10n.publishErrorGeneric);
    }
  }

  // -------------------------------------------------------------------------
  // UI
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final form = ref.watch(publishFormProvider);
    final busy = form.isSubmitting;

    // No iOS a barra de separadores flutua por cima do conteúdo (extendBody):
    // a sua altura chega por aqui. No Android é 0.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final nameEmpty = form.name.trim().isEmpty;
    final descriptionEmpty = form.description.trim().isEmpty;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: AbsorbPointer(
                absorbing: busy,
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverAppBar.medium(
                      pinned: true,
                      automaticallyImplyLeading: false,
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      surfaceTintColor: Colors.transparent,
                      backgroundColor: theme.scaffoldBackgroundColor,
                      title: Text(
                        l10n.publishTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      actions: [
                        if (form.isDirty)
                          TextButton(
                            onPressed: _confirmClear,
                            child: Text(l10n.publishClear),
                          ),
                        const SizedBox(width: 8),
                      ],
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverList.list(
                        children: [
                          // Fotos
                          PublishSectionLabel(
                            l10n.publishPhotosLabel,
                            trailing: form.photos.isEmpty
                                ? null
                                : Text(
                                    '${form.photos.length}/${PublishImageRules.maxPhotos}',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                          PublishPhotoGrid(
                            photos: form.photos,
                            isProcessing: form.isProcessingPhotos,
                            enabled: !busy,
                            onAdd: _addPhotos,
                            onRemove: _notifier.removePhoto,
                          ),
                          const SizedBox(height: 28),

                          // Título
                          PublishSectionLabel(l10n.publishNameLabel),
                          TextField(
                            controller: _nameCtrl,
                            focusNode: _nameFocus,
                            enabled: !busy,
                            maxLength: PublishLimits.nameMaxLength,
                            maxLengthEnforcement: MaxLengthEnforcement.enforced,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            onChanged: _notifier.setName,
                            onSubmitted: (_) => _descriptionFocus.requestFocus(),
                            decoration: InputDecoration(
                              hintText: l10n.publishNameHint,
                              errorText: _nameTouched && nameEmpty
                                  ? l10n.publishRequiredField
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Descrição
                          PublishSectionLabel(l10n.publishDescriptionLabel),
                          TextField(
                            controller: _descriptionCtrl,
                            focusNode: _descriptionFocus,
                            enabled: !busy,
                            minLines: 4,
                            maxLines: 8,
                            maxLength: PublishLimits.descriptionMaxLength,
                            maxLengthEnforcement: MaxLengthEnforcement.enforced,
                            textCapitalization: TextCapitalization.sentences,
                            keyboardType: TextInputType.multiline,
                            onChanged: _notifier.setDescription,
                            decoration: InputDecoration(
                              hintText: l10n.publishDescriptionHint,
                              alignLabelWithHint: true,
                              errorText: _descriptionTouched && descriptionEmpty
                                  ? l10n.publishRequiredField
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Categoria
                          PublishSectionLabel(l10n.publishCategoryLabel),
                          PublishCategoryChips(
                            selectedId: form.categoryId,
                            enabled: !busy,
                            onSelected: _notifier.setCategory,
                          ),
                          const SizedBox(height: 28),

                          // Localização
                          PublishSectionLabel(l10n.publishLocationLabel),
                          PublishLocationField(
                            selected: form.location,
                            enabled: !busy,
                            onSelected: _notifier.setLocation,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Botão fixo em baixo.
          _SubmitBar(
            label: l10n.publishSubmit,
            enabled: form.canSubmit,
            loading: busy,
            bottomInset: bottomInset,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.label,
    required this.enabled,
    required this.loading,
    required this.bottomInset,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final bool loading;
  final double bottomInset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
        child: FilledButton(
          // Desativado enquanto envia: impede envios repetidos.
          onPressed: enabled && !loading ? onPressed : null,
          child: loading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: scheme.onPrimary,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.volunteer_activism_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(label),
                  ],
                ),
        ),
      ),
    );
  }
}
