import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Retina Lens'**
  String get appTitle;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Retina Lens maps the blood vessels in a photo of the back of the eye (a fundus image).'**
  String get consentIntro;

  /// No description provided for @consentOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Everything runs on this phone. Photos never leave the device.'**
  String get consentOnDevice;

  /// No description provided for @consentEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Saved results are encrypted with a key kept in the phone\'s secure keystore.'**
  String get consentEncrypted;

  /// No description provided for @consentNotMedical.
  ///
  /// In en, this message translates to:
  /// **'This is not a medical device. Results are for research and education, not for diagnosis or treatment.'**
  String get consentNotMedical;

  /// No description provided for @consentDelete.
  ///
  /// In en, this message translates to:
  /// **'You can delete all saved data at any time in Settings.'**
  String get consentDelete;

  /// No description provided for @consentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I understand that Retina Lens does not give a diagnosis.'**
  String get consentCheckbox;

  /// No description provided for @consentAccept.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get consentAccept;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No analyses yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a fundus photo to see its vessel map.'**
  String get homeEmptyBody;

  /// No description provided for @newAnalysis.
  ///
  /// In en, this message translates to:
  /// **'New analysis'**
  String get newAnalysis;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get fromGallery;

  /// No description provided for @fromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get fromCamera;

  /// No description provided for @historyDensity.
  ///
  /// In en, this message translates to:
  /// **'Vessel density {value}'**
  String historyDensity(String value);

  /// No description provided for @lowQualityTag.
  ///
  /// In en, this message translates to:
  /// **'Low quality'**
  String get lowQualityTag;

  /// No description provided for @analyzeRunning.
  ///
  /// In en, this message translates to:
  /// **'Mapping vessels on your phone…'**
  String get analyzeRunning;

  /// No description provided for @analyzeFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed: {error}'**
  String analyzeFailed(String error);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Vessel map'**
  String get resultTitle;

  /// No description provided for @vesselDensity.
  ///
  /// In en, this message translates to:
  /// **'Vessel density'**
  String get vesselDensity;

  /// No description provided for @vesselDensityHelp.
  ///
  /// In en, this message translates to:
  /// **'Share of the visible retina covered by vessels.'**
  String get vesselDensityHelp;

  /// No description provided for @sharpness.
  ///
  /// In en, this message translates to:
  /// **'Sharpness'**
  String get sharpness;

  /// No description provided for @inferenceTime.
  ///
  /// In en, this message translates to:
  /// **'Model time'**
  String get inferenceTime;

  /// No description provided for @milliseconds.
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String milliseconds(int value);

  /// No description provided for @overlayOpacity.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get overlayOpacity;

  /// No description provided for @lowQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo too blurry'**
  String get lowQualityTitle;

  /// No description provided for @lowQualityBody.
  ///
  /// In en, this message translates to:
  /// **'Blur hides thin vessels, so the density shown is too low. Retake a sharper photo before comparing results.'**
  String get lowQualityBody;

  /// No description provided for @notDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Not a diagnosis. Research and education only.'**
  String get notDiagnosis;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this analysis?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The photo and its vessel map are removed from this phone. This cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'This analysis no longer exists.'**
  String get notFound;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// No description provided for @deleteAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All photos, vessel maps and the encryption key are removed from this phone. This cannot be undone.'**
  String get deleteAllConfirmBody;

  /// No description provided for @deleteAllDone.
  ///
  /// In en, this message translates to:
  /// **'All data deleted.'**
  String get deleteAllDone;

  /// No description provided for @withdrawConsent.
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent'**
  String get withdrawConsent;

  /// No description provided for @aboutModel.
  ///
  /// In en, this message translates to:
  /// **'About the model'**
  String get aboutModel;

  /// No description provided for @aboutModelBody.
  ///
  /// In en, this message translates to:
  /// **'U-Net with a ResNet-34 encoder, trained on CHASE_DB1. Dice 0.82 on the CHASE_DB1 test split with the research pipeline, 0.83 and 0.80 on two test images through this app\'s on-device pipeline. Children\'s eyes from one hospital: accuracy on other cameras and populations is not established.'**
  String get aboutModelBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
