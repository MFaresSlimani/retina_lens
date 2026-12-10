import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive app settings. Health data never goes here.
abstract interface class SettingsRepository {
  /// Bump when the consent text changes materially, so users see it again.
  static const currentConsentVersion = 1;

  Future<bool> hasConsented();
  Future<void> giveConsent();
  Future<void> withdrawConsent();

  /// `null` means follow the system language.
  Future<Locale?> locale();
  Future<void> setLocale(Locale? locale);
}

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _consentKey = 'consent.version';
  static const _localeKey = 'ui.locale';

  @override
  Future<bool> hasConsented() async =>
      (await _prefs.getInt(_consentKey) ?? 0) >=
      SettingsRepository.currentConsentVersion;

  @override
  Future<void> giveConsent() =>
      _prefs.setInt(_consentKey, SettingsRepository.currentConsentVersion);

  @override
  Future<void> withdrawConsent() => _prefs.remove(_consentKey);

  @override
  Future<Locale?> locale() async {
    final code = await _prefs.getString(_localeKey);
    return code == null ? null : Locale(code);
  }

  @override
  Future<void> setLocale(Locale? locale) => locale == null
      ? _prefs.remove(_localeKey)
      : _prefs.setString(_localeKey, locale.languageCode);
}

/// For tests and previews.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this.consented = false, this.savedLocale});

  bool consented;
  Locale? savedLocale;

  @override
  Future<bool> hasConsented() async => consented;
  @override
  Future<void> giveConsent() async => consented = true;
  @override
  Future<void> withdrawConsent() async => consented = false;
  @override
  Future<Locale?> locale() async => savedLocale;
  @override
  Future<void> setLocale(Locale? locale) async => savedLocale = locale;
}
