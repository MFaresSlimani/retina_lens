import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/settings/settings_repository.dart';
import 'core/storage/encrypted_store.dart';
import 'features/analysis/data/analysis_repository.dart';
import 'features/analysis/data/vessel_segmenter.dart';
import 'features/analysis/domain/analysis.dart';

// Infrastructure. Overridden in tests with fakes.

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => PrefsSettingsRepository(SharedPreferencesAsync()),
);

final dataDirectoryProvider = FutureProvider<Directory>((ref) async {
  final base = await getApplicationSupportDirectory();
  return Directory('${base.path}${Platform.pathSeparator}analyses');
});

final keyStoreProvider = Provider<KeyStore>((ref) => SecureKeyStore());

final analysisRepositoryProvider = FutureProvider<AnalysisRepository>((
  ref,
) async {
  final dir = await ref.watch(dataDirectoryProvider.future);
  return AnalysisRepository(
    EncryptedStore(directory: dir, keyStore: ref.watch(keyStoreProvider)),
  );
});

final segmenterProvider = Provider<VesselSegmenter>(
  (ref) => TfliteVesselSegmenter(),
);

// App state.

class ConsentNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(settingsRepositoryProvider).hasConsented();

  Future<void> accept() async {
    await ref.read(settingsRepositoryProvider).giveConsent();
    state = const AsyncData(true);
  }

  Future<void> withdraw() async {
    await ref.read(settingsRepositoryProvider).withdrawConsent();
    state = const AsyncData(false);
  }
}

final consentProvider = AsyncNotifierProvider<ConsentNotifier, bool>(
  ConsentNotifier.new,
);

class LocaleNotifier extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() => ref.watch(settingsRepositoryProvider).locale();

  Future<void> set(Locale? locale) async {
    await ref.read(settingsRepositoryProvider).setLocale(locale);
    state = AsyncData(locale);
  }
}

final localeProvider = AsyncNotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

class HistoryNotifier extends AsyncNotifier<List<Analysis>> {
  @override
  Future<List<Analysis>> build() async =>
      (await ref.watch(analysisRepositoryProvider.future)).list();

  Future<void> add(
    Analysis analysis, {
    required Uint8List photo,
    required Uint8List overlayPng,
  }) async {
    final repo = await ref.read(analysisRepositoryProvider.future);
    await repo.save(analysis, photo: photo, overlayPng: overlayPng);
    ref.invalidateSelf();
  }

  Future<void> remove(Analysis analysis) async {
    final repo = await ref.read(analysisRepositoryProvider.future);
    await repo.delete(analysis);
    ref.invalidateSelf();
  }

  Future<void> removeAll() async {
    final repo = await ref.read(analysisRepositoryProvider.future);
    await repo.deleteAll();
    ref.invalidateSelf();
  }
}

final historyProvider = AsyncNotifierProvider<HistoryNotifier, List<Analysis>>(
  HistoryNotifier.new,
);

/// Photo and overlay of one saved analysis, decrypted on demand.
final analysisImagesProvider = FutureProvider.autoDispose
    .family<({Uint8List photo, Uint8List overlay})?, String>((ref, id) async {
      final repo = await ref.watch(analysisRepositoryProvider.future);
      final a = await repo.byId(id);
      if (a == null) return null;
      final photo = await repo.photo(a);
      final overlay = await repo.overlay(a);
      if (photo == null || overlay == null) return null;
      return (photo: photo, overlay: overlay);
    });
