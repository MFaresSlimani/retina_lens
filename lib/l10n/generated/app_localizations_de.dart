// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Retina Lens';

  @override
  String get consentTitle => 'Bevor es losgeht';

  @override
  String get consentIntro =>
      'Retina Lens zeigt die Blutgefäße auf einem Foto des Augenhintergrunds (Fundusbild).';

  @override
  String get consentOnDevice =>
      'Alles läuft auf diesem Handy. Fotos verlassen das Gerät nie.';

  @override
  String get consentEncrypted =>
      'Gespeicherte Ergebnisse werden verschlüsselt, der Schlüssel liegt im sicheren Speicher des Handys.';

  @override
  String get consentNotMedical =>
      'Dies ist kein Medizinprodukt. Die Ergebnisse dienen Forschung und Lehre, nicht der Diagnose oder Behandlung.';

  @override
  String get consentDelete =>
      'Alle gespeicherten Daten lassen sich jederzeit in den Einstellungen löschen.';

  @override
  String get consentCheckbox =>
      'Ich verstehe, dass Retina Lens keine Diagnose stellt.';

  @override
  String get consentAccept => 'Weiter';

  @override
  String get homeEmptyTitle => 'Noch keine Analysen';

  @override
  String get homeEmptyBody =>
      'Wähle ein Fundusfoto, um die Gefäßkarte zu sehen.';

  @override
  String get newAnalysis => 'Neue Analyse';

  @override
  String get fromGallery => 'Aus der Galerie';

  @override
  String get fromCamera => 'Foto aufnehmen';

  @override
  String historyDensity(String value) {
    return 'Gefäßdichte $value';
  }

  @override
  String get lowQualityTag => 'Geringe Qualität';

  @override
  String get analyzeRunning => 'Gefäße werden auf dem Handy erkannt…';

  @override
  String analyzeFailed(String error) {
    return 'Analyse fehlgeschlagen: $error';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get back => 'Zurück';

  @override
  String get resultTitle => 'Gefäßkarte';

  @override
  String get vesselDensity => 'Gefäßdichte';

  @override
  String get vesselDensityHelp =>
      'Anteil der sichtbaren Netzhaut, der von Gefäßen bedeckt ist.';

  @override
  String get sharpness => 'Schärfe';

  @override
  String get inferenceTime => 'Modellzeit';

  @override
  String milliseconds(int value) {
    return '$value ms';
  }

  @override
  String get overlayOpacity => 'Overlay';

  @override
  String get lowQualityTitle => 'Foto zu unscharf';

  @override
  String get lowQualityBody =>
      'Unschärfe verdeckt feine Gefäße, daher ist die angezeigte Dichte zu niedrig. Vor einem Vergleich ein schärferes Foto aufnehmen.';

  @override
  String get notDiagnosis => 'Keine Diagnose. Nur für Forschung und Lehre.';

  @override
  String get model => 'Modell';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteConfirmTitle => 'Diese Analyse löschen?';

  @override
  String get deleteConfirmBody =>
      'Foto und Gefäßkarte werden von diesem Handy entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get notFound => 'Diese Analyse existiert nicht mehr.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get deleteAllData => 'Alle Daten löschen';

  @override
  String get deleteAllConfirmBody =>
      'Alle Fotos, Gefäßkarten und der Schlüssel werden von diesem Handy entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get deleteAllDone => 'Alle Daten gelöscht.';

  @override
  String get withdrawConsent => 'Einwilligung widerrufen';

  @override
  String get aboutModel => 'Über das Modell';

  @override
  String get aboutModelBody =>
      'U-Net mit ResNet-34-Encoder, trainiert auf CHASE_DB1. Dice 0,82 auf dem CHASE_DB1-Testsplit mit der Forschungspipeline, 0,83 und 0,80 auf zwei Testbildern über die On-Device-Pipeline dieser App. Kinderaugen aus einer Klinik: Die Genauigkeit für andere Kameras und Bevölkerungsgruppen ist nicht belegt.';
}
