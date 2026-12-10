import 'dart:typed_data';

import '../../../core/storage/encrypted_store.dart';
import '../domain/analysis.dart';

/// Saved analyses: photo, overlay and metadata, each its own encrypted entry.
class AnalysisRepository {
  AnalysisRepository(this._store);

  final EncryptedStore _store;

  Future<void> save(
    Analysis analysis, {
    required Uint8List photo,
    required Uint8List overlayPng,
  }) async {
    // Metadata last: an entry only shows up once its images are on disk.
    await _store.write(analysis.photoKey, photo);
    await _store.write(analysis.overlayKey, overlayPng);
    await _store.writeJson(analysis.metaKey, analysis.toJson());
  }

  /// Newest first. Entries that fail to decrypt are skipped, not fatal.
  Future<List<Analysis>> list() async {
    final ids = (await _store.ids()).where((k) => k.endsWith('.meta'));
    final out = <Analysis>[];
    for (final key in ids) {
      try {
        final json = await _store.readJson(key);
        if (json is Map<String, dynamic>) out.add(Analysis.fromJson(json));
      } on TamperedDataException {
        continue;
      }
    }
    out.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }

  Future<Analysis?> byId(String id) async {
    final json = await _store.readJson('$id.meta');
    return json is Map<String, dynamic> ? Analysis.fromJson(json) : null;
  }

  Future<Uint8List?> photo(Analysis a) => _store.read(a.photoKey);
  Future<Uint8List?> overlay(Analysis a) => _store.read(a.overlayKey);

  Future<void> delete(Analysis a) async {
    await _store.delete(a.metaKey);
    await _store.delete(a.overlayKey);
    await _store.delete(a.photoKey);
  }

  Future<void> deleteAll() => _store.wipe();
}
