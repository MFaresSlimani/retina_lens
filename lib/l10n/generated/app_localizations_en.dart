// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Retina Lens';

  @override
  String get consentTitle => 'Before you start';

  @override
  String get consentIntro =>
      'Retina Lens maps the blood vessels in a photo of the back of the eye (a fundus image).';

  @override
  String get consentOnDevice =>
      'Everything runs on this phone. Photos never leave the device.';

  @override
  String get consentEncrypted =>
      'Saved results are encrypted with a key kept in the phone\'s secure keystore.';

  @override
  String get consentNotMedical =>
      'This is not a medical device. Results are for research and education, not for diagnosis or treatment.';

  @override
  String get consentDelete =>
      'You can delete all saved data at any time in Settings.';

  @override
  String get consentCheckbox =>
      'I understand that Retina Lens does not give a diagnosis.';

  @override
  String get consentAccept => 'Continue';

  @override
  String get homeEmptyTitle => 'No analyses yet';

  @override
  String get homeEmptyBody => 'Pick a fundus photo to see its vessel map.';

  @override
  String get newAnalysis => 'New analysis';

  @override
  String get fromGallery => 'From gallery';

  @override
  String get fromCamera => 'Take photo';

  @override
  String historyDensity(String value) {
    return 'Vessel density $value';
  }

  @override
  String get lowQualityTag => 'Low quality';

  @override
  String get analyzeRunning => 'Mapping vessels on your phone…';

  @override
  String analyzeFailed(String error) {
    return 'Analysis failed: $error';
  }

  @override
  String get retry => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get resultTitle => 'Vessel map';

  @override
  String get vesselDensity => 'Vessel density';

  @override
  String get vesselDensityHelp =>
      'Share of the visible retina covered by vessels.';

  @override
  String get sharpness => 'Sharpness';

  @override
  String get inferenceTime => 'Model time';

  @override
  String milliseconds(int value) {
    return '$value ms';
  }

  @override
  String get overlayOpacity => 'Overlay';

  @override
  String get lowQualityTitle => 'Photo too blurry';

  @override
  String get lowQualityBody =>
      'Blur hides thin vessels, so the density shown is too low. Retake a sharper photo before comparing results.';

  @override
  String get notDiagnosis => 'Not a diagnosis. Research and education only.';

  @override
  String get model => 'Model';

  @override
  String get delete => 'Delete';

  @override
  String get deleteConfirmTitle => 'Delete this analysis?';

  @override
  String get deleteConfirmBody =>
      'The photo and its vessel map are removed from this phone. This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get notFound => 'This analysis no longer exists.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get privacy => 'Privacy';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get deleteAllConfirmBody =>
      'All photos, vessel maps and the encryption key are removed from this phone. This cannot be undone.';

  @override
  String get deleteAllDone => 'All data deleted.';

  @override
  String get withdrawConsent => 'Withdraw consent';

  @override
  String get aboutModel => 'About the model';

  @override
  String get aboutModelBody =>
      'U-Net with a ResNet-34 encoder, trained on CHASE_DB1. Dice 0.82 on the CHASE_DB1 test split with the research pipeline, 0.83 and 0.80 on two test images through this app\'s on-device pipeline. Children\'s eyes from one hospital: accuracy on other cameras and populations is not established.';
}
