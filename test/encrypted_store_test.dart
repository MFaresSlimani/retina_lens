import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:retina_lens/core/storage/encrypted_store.dart';

void main() {
  late Directory dir;
  late EncryptedStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('rl_store_');
    store = EncryptedStore(
      directory: Directory('${dir.path}/data'),
      keyStore: InMemoryKeyStore(),
    );
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('round trip', () async {
    await store.write('a1.photo', [1, 2, 3]);
    expect(await store.read('a1.photo'), [1, 2, 3]);
  });

  test('files on disk are not plaintext', () async {
    const secret = 'patient-name-should-not-appear';
    await store.writeJson('a1.meta', {'note': secret});
    final raw = await File(
      '${dir.path}/data/a1.meta.enc',
    ).readAsString(encoding: latin1);
    expect(raw.contains(secret), isFalse);
  });

  test('each write uses a fresh nonce', () async {
    await store.write('x', [9, 9, 9]);
    final first = await File('${dir.path}/data/x.enc').readAsBytes();
    await store.write('x', [9, 9, 9]);
    final second = await File('${dir.path}/data/x.enc').readAsBytes();
    expect(first, isNot(equals(second)));
  });

  test('flipped bit is detected', () async {
    await store.write('a1.photo', List.filled(64, 7));
    final f = File('${dir.path}/data/a1.photo.enc');
    final bytes = await f.readAsBytes();
    bytes[20] ^= 0x01;
    await f.writeAsBytes(bytes);
    expect(store.read('a1.photo'), throwsA(isA<TamperedDataException>()));
  });

  test('file swapped onto another id is rejected', () async {
    await store.write('a1.photo', [1]);
    await store.write('a2.photo', [2]);
    await File(
      '${dir.path}/data/a1.photo.enc',
    ).copy('${dir.path}/data/a2.photo.enc');
    expect(store.read('a2.photo'), throwsA(isA<TamperedDataException>()));
  });

  test('path traversal ids are refused', () async {
    expect(() => store.write('../evil', [1]), throwsArgumentError);
    expect(() => store.write('a/b', [1]), throwsArgumentError);
  });

  test('missing entry reads as null, ids lists entries', () async {
    expect(await store.read('nope'), isNull);
    await store.write('a.meta', [1]);
    await store.write('b.meta', [1]);
    expect((await store.ids())..sort(), ['a.meta', 'b.meta']);
  });

  test('wipe removes every entry, and the store keeps working after', () async {
    await store.write('a', [1]);
    await store.wipe();
    expect(await store.ids(), isEmpty);
    expect(await store.read('a'), isNull);
    await store.write('b', [2]);
    expect(await store.read('b'), [2]);
  });
}
