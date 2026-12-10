import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:retina_lens/app.dart';
import 'package:retina_lens/core/settings/settings_repository.dart';
import 'package:retina_lens/core/storage/encrypted_store.dart';
import 'package:retina_lens/features/analysis/application/analyze_controller.dart';
import 'package:retina_lens/features/analysis/data/vessel_segmenter.dart';
import 'package:retina_lens/features/analysis/domain/analysis.dart';
import 'package:retina_lens/providers.dart';

/// Stands in for TFLite, which needs a device.
class FakeSegmenter implements VesselSegmenter {
  FakeSegmenter({this.sharpness = 15});
  final double sharpness;

  @override
  String get modelName => 'fake';

  @override
  Future<Segmentation> segment(Uint8List photoBytes) async => Segmentation(
    overlayPng: img.encodePng(img.Image(width: 8, height: 8, numChannels: 4)),
    overlayWidth: 8,
    overlayHeight: 8,
    metrics: VesselMetrics(
      vesselDensity: 0.082,
      sharpness: sharpness,
      fovPixels: 64,
    ),
    inferenceMs: 1234,
  );
}

Uint8List _photo() => img.encodePng(
  img.Image(width: 8, height: 8)..clear(img.ColorRgb8(180, 80, 30)),
);

/// Like pumpAndSettle, but lets real file I/O (encryption, temp dirs) finish
/// between frames. pumpAndSettle alone never settles while a loading spinner
/// animates and the work it waits for runs outside the fake clock.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        !tester.binding.hasScheduledFrame) {
      return;
    }
  }
}

/// Pump frames and let real async work run until [finder] matches.
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

/// Start the analysis in the real-time zone (file I/O never completes in the
/// fake clock) without awaiting it: Riverpod rebuilds on frames, which only
/// come from pump().
Future<void> startAnalysis(WidgetTester tester, ProviderContainer c) =>
    tester.runAsync(() async {
      unawaited(c.read(analyzeControllerProvider.notifier).run(_photo()));
    });

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('rl_app_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  ProviderContainer container({
    bool consented = false,
    Locale? locale,
    double sharpness = 15,
  }) => ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(consented: consented, savedLocale: locale),
      ),
      dataDirectoryProvider.overrideWith((ref) async => dir),
      keyStoreProvider.overrideWithValue(InMemoryKeyStore()),
      segmenterProvider.overrideWithValue(FakeSegmenter(sharpness: sharpness)),
    ],
  );

  Future<void> pumpApp(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const RetinaLensApp()),
    );
    await settle(tester);
  }

  testWidgets('consent gates the app until the box is ticked', (tester) async {
    final c = container(locale: const Locale('en'));
    addTearDown(c.dispose);
    await pumpApp(tester, c);

    expect(find.text('Before you start'), findsOneWidget);
    final accept = find.byKey(const Key('consent-accept'));
    await tester.scrollUntilVisible(accept, 200);
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);

    await tester.tap(find.byKey(const Key('consent-checkbox')));
    await settle(tester);
    await tester.tap(accept);
    await settle(tester);

    expect(find.text('No analyses yet'), findsOneWidget);
  });

  testWidgets('an analysis is saved encrypted and opens with its metrics', (
    tester,
  ) async {
    final c = container(consented: true, locale: const Locale('en'));
    addTearDown(c.dispose);
    await pumpApp(tester, c);

    await startAnalysis(tester, c);
    await pumpUntil(tester, find.textContaining('Vessel density 8.2%'));

    expect(find.textContaining('Vessel density 8.2%'), findsOneWidget);
    final onDisk = dir.listSync().map((e) => e.uri.pathSegments.last).toList();
    expect(onDisk.where((n) => n.endsWith('.enc')), hasLength(3));

    await tester.tap(find.textContaining('Vessel density'));
    await pumpUntil(tester, find.text('Vessel map'));
    await settle(tester);
    // The metrics card sits below the image: scroll it into view first.
    await tester.scrollUntilVisible(find.text('1234 ms'), 200);
    expect(find.text('1234 ms'), findsOneWidget);
    expect(find.text('Photo too blurry'), findsNothing);
  });

  testWidgets('blurry photos are flagged', (tester) async {
    final c = container(
      consented: true,
      locale: const Locale('en'),
      sharpness: 1.2,
    );
    addTearDown(c.dispose);
    await pumpApp(tester, c);

    await startAnalysis(tester, c);
    await pumpUntil(tester, find.text('Low quality'));
    expect(find.text('Low quality'), findsOneWidget);
  });

  testWidgets('German UI', (tester) async {
    final c = container(consented: true, locale: const Locale('de'));
    addTearDown(c.dispose);
    await pumpApp(tester, c);
    expect(find.text('Noch keine Analysen'), findsOneWidget);
    expect(find.text('Neue Analyse'), findsOneWidget);
  });
}
