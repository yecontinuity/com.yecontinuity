// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'YEContinuity';

  @override
  String get tabHome => 'Início';

  @override
  String get tabExplorer => 'Explorar';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get tabSettings => 'Definições';

  @override
  String get tabAdd => 'Adicionar';

  @override
  String get tabOrders => 'Pedidos';

  @override
  String get homeTitle => 'Início';

  @override
  String get homeBody => 'Cada separador mantém a sua própria pilha de navegação e posição de scroll.';

  @override
  String get openDetails => 'Abrir detalhes';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
      zero: 'Sem itens',
    );
    return '$_temp0';
  }

  @override
  String detailsTitle(String id) {
    return 'Item $id';
  }

  @override
  String get searchTitle => 'Pesquisa';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Predefinição do sistema';

  @override
  String get searchHint => 'Pesquisar produtos';

  @override
  String get availableItems => 'Os artigos disponíveis';

  @override
  String get seeMore => 'Ver mais';

  @override
  String greeting(String name) {
    return 'Olá, $name!';
  }

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get skip => 'Saltar';

  @override
  String get publishTitle => 'Doar um artigo';

  @override
  String get publishClear => 'Limpar';

  @override
  String get publishPhotosLabel => 'Fotos';

  @override
  String publishPhotosHint(int max) {
    return 'Adiciona até $max fotos. A primeira é a capa.';
  }

  @override
  String get publishCover => 'Capa';

  @override
  String get publishAddPhoto => 'Adicionar';

  @override
  String get publishFromCamera => 'Tirar foto';

  @override
  String get publishFromGallery => 'Escolher da galeria';

  @override
  String get publishRemovePhoto => 'Remover foto';

  @override
  String get publishProcessingPhotos => 'A preparar as fotos…';

  @override
  String get publishNameLabel => 'Título';

  @override
  String get publishNameHint => 'Ex.: Cadeira de madeira';

  @override
  String get publishDescriptionLabel => 'Descrição';

  @override
  String get publishDescriptionHint => 'Estado, medidas e outros detalhes úteis';

  @override
  String get publishCategoryLabel => 'Categoria';

  @override
  String get publishLocationLabel => 'Localização';

  @override
  String get publishLocationHint => 'Escolhe a cidade';

  @override
  String get publishLocationSearch => 'Pesquisar cidade';

  @override
  String get publishLocationEmpty => 'Nenhuma cidade encontrada';

  @override
  String get publishSubmit => 'Doar';

  @override
  String get publishRequiredField => 'Campo obrigatório';

  @override
  String get publishPhotosRequired => 'Adiciona pelo menos uma foto';

  @override
  String publishPhotosLimit(int max) {
    return 'Podes adicionar no máximo $max fotos.';
  }

  @override
  String get publishPhotoTypeError => 'Algumas fotos não estão num formato suportado.';

  @override
  String get publishPhotoSizeError => 'Algumas fotos têm mais de 10 MB.';

  @override
  String get publishPhotoReadError => 'Não foi possível usar algumas fotos.';

  @override
  String get publishPickerError => 'Não foi possível abrir a câmara ou a galeria.';

  @override
  String get publishLoadError => 'Não foi possível carregar os dados.';

  @override
  String get publishRetry => 'Tentar novamente';

  @override
  String get publishSuccess => 'Produto criado';

  @override
  String get publishErrorGeneric => 'Não foi possível publicar. Tenta novamente.';

  @override
  String get publishErrorInvalid => 'Alguns dados não são válidos. Revê o formulário.';

  @override
  String get publishErrorNetwork => 'Sem ligação. Verifica a internet e tenta novamente.';

  @override
  String get publishClearTitle => 'Limpar o formulário?';

  @override
  String get publishClearMessage => 'Vais perder as fotos e o texto que adicionaste.';

  @override
  String get publishCancel => 'Cancelar';
}
