import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

/// Regras das fotos do artigo (iguais às da web: InputFile.vue).
class PublishImageRules {
  PublishImageRules._();

  /// Número máximo de fotos por artigo.
  static const int maxPhotos = 10;

  /// Tamanho máximo de cada ficheiro (10 MB), antes e depois de comprimir.
  static const int maxBytes = 10 * 1024 * 1024;

  /// Lado mínimo de referência na compressão. A foto é reduzida até o lado
  /// mais curto ter cerca de 1600 px (nunca é aumentada).
  static const int targetSize = 1600;

  /// Qualidade JPEG da compressão.
  static const int jpegQuality = 82;
}

/// Formatos aceites, detetados pelo conteúdo do ficheiro (magic bytes) e não
/// pela extensão ou pelo nome, que podem ser falsificados.
enum DetectedImageType { jpeg, png, webp, heic, unsupported }

/// Lê os primeiros bytes do ficheiro e devolve o formato real.
///
/// AVIF é recusado (tal como na web). Qualquer outro formato é recusado.
DetectedImageType detectImageType(Uint8List bytes) {
  bool startsWith(List<int> sig, [int offset = 0]) {
    if (bytes.length < offset + sig.length) return false;
    for (var i = 0; i < sig.length; i++) {
      if (bytes[offset + i] != sig[i]) return false;
    }
    return true;
  }

  // JPEG: FF D8 FF
  if (startsWith(const [0xFF, 0xD8, 0xFF])) return DetectedImageType.jpeg;

  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return DetectedImageType.png;
  }

  // WEBP: "RIFF" .... "WEBP"
  if (startsWith('RIFF'.codeUnits) && startsWith('WEBP'.codeUnits, 8)) {
    return DetectedImageType.webp;
  }

  // HEIC/HEIF: .... "ftyp" + marca. AVIF usa a mesma caixa, com outra marca.
  if (startsWith('ftyp'.codeUnits, 4) && bytes.length >= 12) {
    final brand = String.fromCharCodes(bytes.sublist(8, 12));
    const heicBrands = {
      'heic', 'heix', 'hevc', 'hevx', 'heim', 'heis', 'mif1', 'msf1',
    };
    if (heicBrands.contains(brand)) return DetectedImageType.heic;
  }

  return DetectedImageType.unsupported;
}

/// Porque é que uma foto foi recusada.
enum PhotoRejection { unsupportedType, tooLarge, unreadable }

/// Resultado de preparar uma foto: os bytes prontos a enviar ou o motivo da
/// recusa.
class PreparedPhoto {
  const PreparedPhoto.ok(Uint8List this.bytes) : rejection = null;
  const PreparedPhoto.rejected(PhotoRejection this.rejection) : bytes = null;

  final Uint8List? bytes;
  final PhotoRejection? rejection;

  bool get isOk => bytes != null;
}

/// Valida e comprime uma foto escolhida pelo utilizador.
///
/// 1. Confirma o tamanho (máx. 10 MB) sem ler o ficheiro todo.
/// 2. Confirma o formato pelos magic bytes.
/// 3. Converte para JPEG, reduz para ~1600 px e remove os metadados EXIF
///    (incluindo a localização GPS). A orientação é aplicada antes de
///    remover o EXIF, por isso a foto não fica rodada.
/// 4. Confirma que o resultado é mesmo um JPEG e não passa dos 10 MB.
///
/// Nunca regista o conteúdo nem o caminho do ficheiro.
Future<PreparedPhoto> preparePhoto(XFile file) async {
  try {
    if (await file.length() > PublishImageRules.maxBytes) {
      return const PreparedPhoto.rejected(PhotoRejection.tooLarge);
    }

    final original = await file.readAsBytes();
    if (detectImageType(original) == DetectedImageType.unsupported) {
      return const PreparedPhoto.rejected(PhotoRejection.unsupportedType);
    }

    final compressed = await FlutterImageCompress.compressWithList(
      original,
      minWidth: PublishImageRules.targetSize,
      minHeight: PublishImageRules.targetSize,
      quality: PublishImageRules.jpegQuality,
      format: CompressFormat.jpeg,
      keepExif: false,
      autoCorrectionAngle: true,
    );

    if (compressed.isEmpty ||
        detectImageType(compressed) != DetectedImageType.jpeg) {
      return const PreparedPhoto.rejected(PhotoRejection.unreadable);
    }
    if (compressed.length > PublishImageRules.maxBytes) {
      return const PreparedPhoto.rejected(PhotoRejection.tooLarge);
    }

    return PreparedPhoto.ok(compressed);
  } catch (_) {
    // Sem detalhes técnicos: a foto simplesmente não pôde ser usada.
    return const PreparedPhoto.rejected(PhotoRejection.unreadable);
  }
}
