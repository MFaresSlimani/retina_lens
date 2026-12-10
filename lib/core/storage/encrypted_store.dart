import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the 256-bit data key lives. The key never touches the files it protects.
abstract interface class KeyStore {
  Future<List<int>> loadOrCreateKey();
  Future<void> deleteKey();
}

/// Key in the platform keystore (Android Keystore / iOS Keychain).
class SecureKeyStore implements KeyStore {
  SecureKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _name = 'retina_lens.data_key.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<List<int>> loadOrCreateKey() async {
    final existing = await _storage.read(key: _name);
    if (existing != null) return base64Decode(existing);
    final rnd = Random.secure();
    final key = List<int>.generate(32, (_) => rnd.nextInt(256));
    await _storage.write(key: _name, value: base64Encode(key));
    return key;
  }

  @override
  Future<void> deleteKey() => _storage.delete(key: _name);
}

/// For tests.
class InMemoryKeyStore implements KeyStore {
  List<int>? _key;

  @override
  Future<List<int>> loadOrCreateKey() async =>
      _key ??= List<int>.generate(32, (i) => (i * 37 + 11) % 256);

  @override
  Future<void> deleteKey() async => _key = null;
}

class TamperedDataException implements Exception {
  TamperedDataException(this.id);
  final String id;
  @override
  String toString() => 'TamperedDataException: "$id" failed authentication';
}

/// Small encrypted blob store: one AES-256-GCM file per entry.
///
/// File layout: `nonce (12 bytes) | ciphertext | tag (16 bytes)`.
/// The entry id is bound as associated data, so a file copied or renamed
/// onto another entry fails authentication instead of decrypting.
class EncryptedStore {
  EncryptedStore({required this.directory, required this.keyStore});

  final Directory directory;
  final KeyStore keyStore;
  final _algo = AesGcm.with256bits();
  SecretKey? _key;

  static final _validId = RegExp(r'^[A-Za-z0-9._-]{1,128}$');

  Future<SecretKey> _secretKey() async =>
      _key ??= SecretKey(await keyStore.loadOrCreateKey());

  File _file(String id) {
    if (!_validId.hasMatch(id) || id.contains('..')) {
      throw ArgumentError.value(
        id,
        'id',
        'only letters, digits, . _ - allowed',
      );
    }
    return File('${directory.path}${Platform.pathSeparator}$id.enc');
  }

  Future<void> write(String id, List<int> clear) async {
    final box = await _algo.encrypt(
      clear,
      secretKey: await _secretKey(),
      nonce: _algo.newNonce(),
      aad: utf8.encode(id),
    );
    await directory.create(recursive: true);
    final target = _file(id);
    // Write then rename, so a crash never leaves a half-written entry.
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsBytes(box.concatenation(), flush: true);
    await tmp.rename(target.path);
  }

  Future<Uint8List?> read(String id) async {
    final f = _file(id);
    if (!await f.exists()) return null;
    final box = SecretBox.fromConcatenation(
      await f.readAsBytes(),
      nonceLength: _algo.nonceLength,
      macLength: _algo.macAlgorithm.macLength,
    );
    try {
      final clear = await _algo.decrypt(
        box,
        secretKey: await _secretKey(),
        aad: utf8.encode(id),
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw TamperedDataException(id);
    }
  }

  Future<void> writeJson(String id, Object json) =>
      write(id, utf8.encode(jsonEncode(json)));

  Future<Object?> readJson(String id) async {
    final bytes = await read(id);
    return bytes == null ? null : jsonDecode(utf8.decode(bytes));
  }

  Future<void> delete(String id) async {
    final f = _file(id);
    if (await f.exists()) await f.delete();
  }

  /// Ids of all entries, unordered.
  Future<List<String>> ids() async {
    if (!await directory.exists()) return const [];
    return directory
        .list()
        .where((e) => e is File && e.path.endsWith('.enc'))
        .map((e) {
          final name = e.uri.pathSegments.last;
          return name.substring(0, name.length - 4);
        })
        .toList();
  }

  /// Delete every entry and the key. Old files would be unreadable anyway.
  Future<void> wipe() async {
    if (await directory.exists()) await directory.delete(recursive: true);
    await keyStore.deleteKey();
    _key = null;
  }
}
