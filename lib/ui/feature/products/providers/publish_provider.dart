import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yecontinuity/core/constants.dart';
import 'package:yecontinuity/core/dio_client.dart';
import 'package:yecontinuity/domain/produts/category.dart';
import 'package:yecontinuity/domain/produts/location_option.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/products/utils/publish_images.dart';

// ---------------------------------------------------------------------------
// Limites dos textos
// ---------------------------------------------------------------------------

class PublishLimits {
  PublishLimits._();

  static const int nameMaxLength = 80;
  static const int descriptionMaxLength = 1000;
}

bool _isUnauthorized(Object e) =>
    e is DioException && e.response?.statusCode == 401;

// ---------------------------------------------------------------------------
// Categorias e cidades
// ---------------------------------------------------------------------------

/// Categoria genérica "Outros" (aceita também "Outro", "Other" e "Others").
bool _isOtherCategory(Category c) {
  const names = {'outros', 'outro', 'other', 'others'};
  return names.contains(c.name.trim().toLowerCase());
}

/// Categorias (`GET /api/Categories`). Em 401 faz logout.
final publishCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final dio = ref.read(authenticatedDioProvider);
  try {
    final res = await dio.get<List<dynamic>>(ApiConstants.categories);
    final list = (res.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
    // "Outros" fica sempre no fim; as restantes mantêm a ordem da API.
    return [
      ...list.where((c) => !_isOtherCategory(c)),
      ...list.where(_isOtherCategory),
    ];
  } catch (e) {
    if (_isUnauthorized(e)) await ref.read(authProvider.notifier).logout();
    rethrow;
  }
});

/// Cidades (`GET /api/Locations`), ordenadas por nome. Em 401 faz logout.
final publishLocationsProvider = FutureProvider<List<LocationOption>>((
  ref,
) async {
  final dio = ref.read(authenticatedDioProvider);
  try {
    final res = await dio.get<List<dynamic>>(ApiConstants.locations);
    final list = (res.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(LocationOption.fromJson)
        .toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  } catch (e) {
    if (_isUnauthorized(e)) await ref.read(authProvider.notifier).logout();
    rethrow;
  }
});

// ---------------------------------------------------------------------------
// Estado do formulário
// ---------------------------------------------------------------------------

/// Foto já validada e comprimida (JPEG sem EXIF), pronta a enviar.
class PublishPhoto {
  const PublishPhoto({required this.key, required this.bytes});

  /// Chave única, só para a lista no ecrã.
  final int key;
  final Uint8List bytes;
}

class PublishFormState {
  const PublishFormState({
    this.photos = const [],
    this.name = '',
    this.description = '',
    this.categoryId,
    this.location,
    this.isProcessingPhotos = false,
    this.isSubmitting = false,
  });

  final List<PublishPhoto> photos;
  final String name;
  final String description;
  final int? categoryId;
  final LocationOption? location;
  final bool isProcessingPhotos;
  final bool isSubmitting;

  int get remainingPhotos => PublishImageRules.maxPhotos - photos.length;

  bool get isDirty =>
      photos.isNotEmpty ||
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      categoryId != null ||
      location != null;

  /// Igual à validação da web: todos os campos obrigatórios e pelo menos
  /// uma foto.
  bool get isValid {
    final n = name.trim();
    final d = description.trim();
    return photos.isNotEmpty &&
        photos.length <= PublishImageRules.maxPhotos &&
        n.isNotEmpty &&
        n.length <= PublishLimits.nameMaxLength &&
        d.isNotEmpty &&
        d.length <= PublishLimits.descriptionMaxLength &&
        categoryId != null &&
        location != null;
  }

  bool get canSubmit => isValid && !isSubmitting && !isProcessingPhotos;

  PublishFormState copyWith({
    List<PublishPhoto>? photos,
    String? name,
    String? description,
    int? categoryId,
    LocationOption? location,
    bool? isProcessingPhotos,
    bool? isSubmitting,
  }) {
    return PublishFormState(
      photos: photos ?? this.photos,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      location: location ?? this.location,
      isProcessingPhotos: isProcessingPhotos ?? this.isProcessingPhotos,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

/// Resumo de uma adição de fotos, para o ecrã avisar o utilizador.
class AddPhotosResult {
  const AddPhotosResult({
    this.added = 0,
    this.rejectedType = 0,
    this.rejectedSize = 0,
    this.rejectedUnreadable = 0,
    this.overLimit = 0,
  });

  final int added;
  final int rejectedType;
  final int rejectedSize;
  final int rejectedUnreadable;
  final int overLimit;
}

/// Erros possíveis ao publicar. O ecrã mostra só mensagens genéricas.
enum PublishError { invalidForm, invalidData, unauthorized, network, unknown }

class PublishResult {
  const PublishResult.success(this.productId) : error = null;
  const PublishResult.failure(PublishError this.error) : productId = null;

  /// Id do artigo criado (pode ser nulo se a API não o devolver).
  final String? productId;
  final PublishError? error;

  bool get isSuccess => error == null;
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

/// Estado do formulário de publicar artigo.
///
/// Não é autoDispose: ao mudar de separador o que foi escrito mantém-se.
class PublishFormNotifier extends Notifier<PublishFormState> {
  int _nextKey = 0;

  @override
  PublishFormState build() {
    // Se o utilizador mudar (logout/login), o formulário começa vazio.
    ref.watch(
      authProvider.select(
        (a) => a is AuthStateAuthenticated ? a.user.id : null,
      ),
    );
    return const PublishFormState();
  }

  void setName(String value) => state = state.copyWith(name: value);

  void setDescription(String value) =>
      state = state.copyWith(description: value);

  void setCategory(int id) => state = state.copyWith(categoryId: id);

  void setLocation(LocationOption location) =>
      state = state.copyWith(location: location);

  void removePhoto(int key) => state = state.copyWith(
    photos: state.photos.where((p) => p.key != key).toList(),
  );

  void reset() {
    if (state.isSubmitting) return;
    state = const PublishFormState();
  }

  /// Valida e comprime as fotos escolhidas e junta as aceites.
  Future<AddPhotosResult> addPhotos(List<XFile> files) async {
    if (files.isEmpty || state.isProcessingPhotos || state.isSubmitting) {
      return const AddPhotosResult();
    }

    final room = state.remainingPhotos;
    final toProcess = files.take(room < 0 ? 0 : room).toList();
    final overLimit = files.length - toProcess.length;

    state = state.copyWith(isProcessingPhotos: true);

    var type = 0, size = 0, unreadable = 0;
    final accepted = <PublishPhoto>[];
    for (final file in toProcess) {
      final prepared = await preparePhoto(file);
      if (!ref.mounted) return const AddPhotosResult();
      if (prepared.isOk) {
        accepted.add(PublishPhoto(key: _nextKey++, bytes: prepared.bytes!));
      } else {
        switch (prepared.rejection!) {
          case PhotoRejection.unsupportedType:
            type++;
          case PhotoRejection.tooLarge:
            size++;
          case PhotoRejection.unreadable:
            unreadable++;
        }
      }
    }

    // Volta a confirmar o limite (o estado pode ter mudado entretanto).
    final merged = [...state.photos, ...accepted];
    final kept = merged.take(PublishImageRules.maxPhotos).toList();
    final dropped = merged.length - kept.length;

    state = state.copyWith(photos: kept, isProcessingPhotos: false);

    return AddPhotosResult(
      added: accepted.length - dropped,
      rejectedType: type,
      rejectedSize: size,
      rejectedUnreadable: unreadable,
      overLimit: overLimit + dropped,
    );
  }

  /// Envia o artigo (`POST /api/Products`, multipart/form-data).
  ///
  /// Bloqueia envios repetidos, envia o token só pelo
  /// authenticatedDioProvider, faz logout em 401 e devolve erros genéricos.
  Future<PublishResult> submit() async {
    if (state.isSubmitting) {
      return const PublishResult.failure(PublishError.invalidForm);
    }
    if (!state.isValid) {
      return const PublishResult.failure(PublishError.invalidForm);
    }

    final snapshot = state;
    state = state.copyWith(isSubmitting: true);

    try {
      final form = FormData();
      form.fields
        ..add(MapEntry('Name', snapshot.name.trim()))
        ..add(MapEntry('Description', snapshot.description.trim()))
        ..add(MapEntry('CategoryId', '${snapshot.categoryId}'))
        ..add(MapEntry('LocationId', '${snapshot.location!.id}'));
      for (var i = 0; i < snapshot.photos.length; i++) {
        form.files.add(
          MapEntry(
            'Images',
            MultipartFile.fromBytes(
              snapshot.photos[i].bytes,
              // Nome neutro: não envia o nome original do ficheiro.
              filename: 'photo_${i + 1}.jpg',
              contentType: DioMediaType('image', 'jpeg'),
            ),
          ),
        );
      }

      final dio = ref.read(authenticatedDioProvider);
      final res = await dio.post<dynamic>(
        ApiConstants.createProduct,
        data: form,
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (!ref.mounted) return const PublishResult.success(null);
      state = const PublishFormState();
      return PublishResult.success(_parseId(res.data));
    } catch (e) {
      if (!ref.mounted) return const PublishResult.failure(PublishError.unknown);
      state = state.copyWith(isSubmitting: false);

      if (_isUnauthorized(e)) {
        await ref.read(authProvider.notifier).logout();
        return const PublishResult.failure(PublishError.unauthorized);
      }
      if (e is DioException) {
        final code = e.response?.statusCode;
        if (code == 400 || code == 413 || code == 415 || code == 422) {
          return const PublishResult.failure(PublishError.invalidData);
        }
        if (e.response == null) {
          return const PublishResult.failure(PublishError.network);
        }
      }
      return const PublishResult.failure(PublishError.unknown);
    }
  }

  /// A API devolve o id do artigo criado. Aceita texto, número ou
  /// `{ "id": ... }`. Só aceita ids seguros para pôr na rota.
  static String? _parseId(dynamic data) {
    Object? raw = data;
    if (raw is Map) raw = raw['id'];
    if (raw == null) return null;
    final id = raw.toString().trim().replaceAll('"', '');
    final safe = RegExp(r'^[A-Za-z0-9\-_]{1,64}$');
    return safe.hasMatch(id) ? id : null;
  }
}

final publishFormProvider =
    NotifierProvider<PublishFormNotifier, PublishFormState>(
      PublishFormNotifier.new,
    );
