import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:retina_lens/core/settings/settings_repository.dart';
import 'package:retina_lens/core/storage/encrypted_store.dart';
import 'package:retina_lens/features/analysis/application/analyze_controller.dart';
import 'package:retina_lens/features/analysis/data/vessel_segmenter.dart';
import 'package:retina_lens/features/analysis/domain/analysis.dart';
import 'package:retina_lens/providers.dart';

class _FakeSegmenter implements VesselSegmenter {
  _FakeSegmenter({this.fail = false});
  final bool fail;

  @override
  String get modelName => 'fake';

  @override
  Future<Segmentation> segment(Uint8List photoBytes) async {
    if (fail) throw const FormatException('bad image');
    return Segmentation(
      overlayPng: img.encodePng(img.Image(width: 4, height: 4, numChannels: 4)),
      overlayWidth: 4,
      overlayHeight: 4,
      metrics: const VesselMetrics(
        vesselDensity: 0.1,
        sharpness: 15,
        fovPixels: 16,
      ),
      inferenceMs: 42,
    );
  }
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('rl_ctrl_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  ProviderContainer make({bool fail = false}) => ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(consented: true),
      ),
      dataDirectoryProvider.overrideWith((ref) async => dir),
      keyStoreProvider.overrideWithValue(InMemoryKeyStore()),
      segmenterProvider.overrideWithValue(_FakeSegmenter(fail: fail)),
    ],
  );

  test(
    'a successful run saves the analysis and lists it',
    () async {
      final c = make();
      addTearDown(c.dispose);
      final sub = c.listen(historyProvider, (_, _) {});
      addTearDown(sub.close);
      expect(await c.read(historyProvider.future), isEmpty);

      await c
          .read(analyzeControllerProvider.notifier)
          .run(Uint8List.fromList([1, 2, 3]));

      final state = c.read(analyzeControllerProvider);
      expect(state, isA<AnalyzeDone>());
      final history = await c.read(historyProvider.future);
      expect(history, hasLength(1));
      expect(history.single.inferenceMs, 42);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );

  test(
    'a failing segmenter ends in AnalyzeFailed and saves nothing',
    () async {
      final c = make(fail: true);
      addTearDown(c.dispose);
      await c
          .read(analyzeControllerProvider.notifier)
          .run(Uint8List.fromList([1]));
      expect(c.read(analyzeControllerProvider), isA<AnalyzeFailed>());
      expect(await c.read(historyProvider.future), isEmpty);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );
}
