// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'YEContinuity';

  @override
  String get tabHome => 'Home';

  @override
  String get tabExplorer => 'Explorer';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabSettings => 'Settings';

  @override
  String get tabAdd => 'Add';

  @override
  String get tabOrders => 'Orders';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeBody => 'Each tab keeps its own navigation stack and scroll position.';

  @override
  String get openDetails => 'Open details';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String detailsTitle(String id) {
    return 'Item $id';
  }

  @override
  String get searchTitle => 'Search';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get searchHint => 'Search products';

  @override
  String get availableItems => 'Available items';

  @override
  String get seeMore => 'See more';

  @override
  String greeting(String name) {
    return 'Hello, $name!';
  }

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get skip => 'Skip';

  @override
  String get publishTitle => 'Donate an item';

  @override
  String get publishClear => 'Clear';

  @override
  String get publishPhotosLabel => 'Photos';

  @override
  String publishPhotosHint(int max) {
    return 'Add up to $max photos. The first one is the cover.';
  }

  @override
  String get publishCover => 'Cover';

  @override
  String get publishAddPhoto => 'Add';

  @override
  String get publishFromCamera => 'Take a photo';

  @override
  String get publishFromGallery => 'Choose from gallery';

  @override
  String get publishRemovePhoto => 'Remove photo';

  @override
  String get publishProcessingPhotos => 'Preparing photos…';

  @override
  String get publishNameLabel => 'Title';

  @override
  String get publishNameHint => 'E.g. Wooden chair';

  @override
  String get publishDescriptionLabel => 'Description';

  @override
  String get publishDescriptionHint => 'Condition, size and other useful details';

  @override
  String get publishCategoryLabel => 'Category';

  @override
  String get publishLocationLabel => 'Location';

  @override
  String get publishLocationHint => 'Choose the city';

  @override
  String get publishLocationSearch => 'Search city';

  @override
  String get publishLocationEmpty => 'No city found';

  @override
  String get publishSubmit => 'Donate';

  @override
  String get publishRequiredField => 'Required field';

  @override
  String get publishPhotosRequired => 'Add at least one photo';

  @override
  String publishPhotosLimit(int max) {
    return 'You can add up to $max photos.';
  }

  @override
  String get publishPhotoTypeError => 'Some photos are not in a supported format.';

  @override
  String get publishPhotoSizeError => 'Some photos are larger than 10 MB.';

  @override
  String get publishPhotoReadError => 'Some photos could not be used.';

  @override
  String get publishPickerError => 'Could not open the camera or gallery.';

  @override
  String get publishLoadError => 'Could not load the data.';

  @override
  String get publishRetry => 'Try again';

  @override
  String get publishSuccess => 'Product created';

  @override
  String get publishErrorGeneric => 'Could not publish. Please try again.';

  @override
  String get publishErrorInvalid => 'Some details are not valid. Please review the form.';

  @override
  String get publishErrorNetwork => 'No connection. Check your internet and try again.';

  @override
  String get publishClearTitle => 'Clear the form?';

  @override
  String get publishClearMessage => 'The photos and text you added will be lost.';

  @override
  String get publishCancel => 'Cancel';
}
