import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'YEContinuity'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get tabExplorer;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @tabAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tabAdd;

  /// No description provided for @tabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeBody.
  ///
  /// In en, this message translates to:
  /// **'Each tab keeps its own navigation stack and scroll position.'**
  String get homeBody;

  /// No description provided for @openDetails.
  ///
  /// In en, this message translates to:
  /// **'Open details'**
  String get openDetails;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemsCount(num count);

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item {id}'**
  String detailsTitle(String id);

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchHint;

  /// No description provided for @availableItems.
  ///
  /// In en, this message translates to:
  /// **'Available items'**
  String get availableItems;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String greeting(String name);

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @publishTitle.
  ///
  /// In en, this message translates to:
  /// **'Donate an item'**
  String get publishTitle;

  /// No description provided for @publishClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get publishClear;

  /// No description provided for @publishPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get publishPhotosLabel;

  /// No description provided for @publishPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Add up to {max} photos. The first one is the cover.'**
  String publishPhotosHint(int max);

  /// No description provided for @publishCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get publishCover;

  /// No description provided for @publishAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get publishAddPhoto;

  /// No description provided for @publishFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get publishFromCamera;

  /// No description provided for @publishFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get publishFromGallery;

  /// No description provided for @publishRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get publishRemovePhoto;

  /// No description provided for @publishProcessingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Preparing photos…'**
  String get publishProcessingPhotos;

  /// No description provided for @publishNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get publishNameLabel;

  /// No description provided for @publishNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Wooden chair'**
  String get publishNameHint;

  /// No description provided for @publishDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get publishDescriptionLabel;

  /// No description provided for @publishDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Condition, size and other useful details'**
  String get publishDescriptionHint;

  /// No description provided for @publishCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get publishCategoryLabel;

  /// No description provided for @publishLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get publishLocationLabel;

  /// No description provided for @publishLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the city'**
  String get publishLocationHint;

  /// No description provided for @publishLocationSearch.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get publishLocationSearch;

  /// No description provided for @publishLocationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No city found'**
  String get publishLocationEmpty;

  /// No description provided for @publishSubmit.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get publishSubmit;

  /// No description provided for @publishRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get publishRequiredField;

  /// No description provided for @publishPhotosRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo'**
  String get publishPhotosRequired;

  /// No description provided for @publishPhotosLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} photos.'**
  String publishPhotosLimit(int max);

  /// No description provided for @publishPhotoTypeError.
  ///
  /// In en, this message translates to:
  /// **'Some photos are not in a supported format.'**
  String get publishPhotoTypeError;

  /// No description provided for @publishPhotoSizeError.
  ///
  /// In en, this message translates to:
  /// **'Some photos are larger than 10 MB.'**
  String get publishPhotoSizeError;

  /// No description provided for @publishPhotoReadError.
  ///
  /// In en, this message translates to:
  /// **'Some photos could not be used.'**
  String get publishPhotoReadError;

  /// No description provided for @publishPickerError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or gallery.'**
  String get publishPickerError;

  /// No description provided for @publishLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the data.'**
  String get publishLoadError;

  /// No description provided for @publishRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get publishRetry;

  /// No description provided for @publishSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product created'**
  String get publishSuccess;

  /// No description provided for @publishErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not publish. Please try again.'**
  String get publishErrorGeneric;

  /// No description provided for @publishErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Please review the form.'**
  String get publishErrorInvalid;

  /// No description provided for @publishErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get publishErrorNetwork;

  /// No description provided for @publishClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the form?'**
  String get publishClearTitle;

  /// No description provided for @publishClearMessage.
  ///
  /// In en, this message translates to:
  /// **'The photos and text you added will be lost.'**
  String get publishClearMessage;

  /// No description provided for @publishCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get publishCancel;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
