import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:retina_lens/features/analysis/domain/analysis.dart';
import 'package:retina_lens/features/analysis/domain/vessel_analysis.dart';

Uint8List _rgb(int w, int h, int r, int g) {
  final out = Uint8List(w * h * 3);
  for (var i = 0; i < w * h; i++) {
    out[i * 3] = r;
    out[i * 3 + 1] = g;
  }
  return out;
}

void main() {
  group('fieldOfView', () {
    test('uses the red-channel threshold from the research code', () {
      final rgb = Uint8List.fromList([
        0,
        0,
        0,
        20,
        0,
        0,
        21,
        0,
        0,
        200,
        50,
        10,
      ]);
      expect(fieldOfView(rgb, 4, 1), [0, 0, 1, 1]);
    });
  });

  group('computeMetrics', () {
    test('density counts only pixels inside the field of view', () {
      final prob = Float32List.fromList([0.9, 0.9, 0.1, 0.9]);
      final fov = Uint8List.fromList([1, 1, 1, 0]);
      final m = computeMetrics(prob, fov, _rgb(2, 2, 100, 100), 2, 2);
      expect(m.vesselDensity, closeTo(2 / 3, 1e-9));
      expect(m.fovPixels, 3);
    });

    test('no field of view means zero density and low quality, not NaN', () {
      final m = computeMetrics(
        Float32List(4),
        Uint8List(4),
        _rgb(2, 2, 0, 0),
        2,
        2,
      );
      expect(m.vesselDensity, 0);
      expect(m.isLowQuality, isTrue);
    });

    test('rejects mismatched sizes', () {
      expect(
        () => computeMetrics(
          Float32List(4),
          Uint8List(3),
          _rgb(2, 2, 0, 0),
          2,
          2,
        ),
        throwsArgumentError,
      );
    });
  });

  group('laplacianVariance', () {
    test('flat image has zero sharpness', () {
      final fov = Uint8List(25)..fillRange(0, 25, 1);
      expect(laplacianVariance(_rgb(5, 5, 100, 80), fov, 5, 5), 0);
    });

    test('a checkerboard is sharper than a smooth ramp', () {
      const w = 16, h = 16;
      final checker = Uint8List(w * h * 3);
      final ramp = Uint8List(w * h * 3);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          checker[(y * w + x) * 3 + 1] = (x + y).isEven ? 200 : 40;
          ramp[(y * w + x) * 3 + 1] = x * 10;
        }
      }
      final fov = Uint8List(w * h)..fillRange(0, w * h, 1);
      expect(
        laplacianVariance(checker, fov, w, h),
        greaterThan(laplacianVariance(ramp, fov, w, h) + 1000),
      );
    });

    test('threshold separates the calibration values', () {
      // Clean CHASE_DB1 photos scored 12 to 18, blurred copies 2.4 or below.
      expect(12.0 >= VesselMetrics.minSharpness, isTrue);
      expect(2.4 < VesselMetrics.minSharpness, isTrue);
    });
  });

  group('vesselOverlayRgba', () {
    test(
      'transparent outside FOV and below threshold - 0.2, opaque at p = 1',
      () {
        final prob = Float32List.fromList([1.0, 1.0, 0.2, 0.6]);
        final fov = Uint8List.fromList([1, 0, 1, 1]);
        final o = vesselOverlayRgba(prob, fov, r: 1, g: 2, b: 3);
        expect(o.sublist(0, 4), [1, 2, 3, 255]);
        expect(o[7], 0); // outside FOV
        expect(o[11], 0); // p too low
        expect(o[15], inExclusiveRange(0, 255)); // partial
      },
    );
  });

  test('cropBox extracts the letterboxed region', () {
    // 4x4 canvas holding 0..15; crop 2x2 at (1, 1).
    final full = Float32List.fromList(List.generate(16, (i) => i.toDouble()));
    expect(cropBox(full, 4, 1, 1, 2, 2), [5, 6, 9, 10]);
  });

  test('Analysis survives a JSON round trip', () {
    final a = Analysis(
      id: 'a1',
      createdAt: DateTime.utc(2026, 12, 10, 2),
      metrics: const VesselMetrics(
        vesselDensity: 0.082,
        sharpness: 18.4,
        fovPixels: 700000,
      ),
      inferenceMs: 1500,
      modelName: 'm',
      overlayWidth: 960,
      overlayHeight: 922,
    );
    final b = Analysis.fromJson(a.toJson());
    expect(b.toJson(), a.toJson());
    expect(b.metrics.isLowQuality, isFalse);
  });
}
