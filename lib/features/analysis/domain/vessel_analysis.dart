import 'dart:typed_data';

import 'analysis.dart';

/// Pure functions on the model output. No Flutter, no I/O: easy to test and
/// safe to run inside a background isolate.

/// Red-channel threshold for the field of view, same as the research code
/// (imaging-agent: `img[..., 0] > 0.08`). Outside the circular FOV the photo
/// is black, and vessel pixels there are meaningless.
const fovRedThreshold = 21; // 0.08 * 255, rounded up

/// Field-of-view mask from packed RGB bytes.
Uint8List fieldOfView(Uint8List rgb, int width, int height) {
  final mask = Uint8List(width * height);
  for (var i = 0, p = 0; i < mask.length; i++, p += 3) {
    if (rgb[p] >= fovRedThreshold) mask[i] = 1;
  }
  return mask;
}

/// Vessel density inside the field of view, plus photo sharpness.
///
/// [prob] and [fov] are row-major, [width] x [height]; [rgb] is the matching
/// packed RGB crop the model saw.
VesselMetrics computeMetrics(
  Float32List prob,
  Uint8List fov,
  Uint8List rgb,
  int width,
  int height, {
  double threshold = 0.5,
}) {
  if (prob.length != fov.length ||
      prob.length != width * height ||
      rgb.length != prob.length * 3) {
    throw ArgumentError(
      'prob, fov and rgb sizes do not match ${width}x$height',
    );
  }
  var inFov = 0, vessel = 0;
  for (var i = 0; i < prob.length; i++) {
    if (fov[i] == 0) continue;
    inFov++;
    if (prob[i] > threshold) vessel++;
  }
  return VesselMetrics(
    vesselDensity: inFov == 0 ? 0 : vessel / inFov,
    sharpness: laplacianVariance(rgb, fov, width, height),
    fovPixels: inFov,
  );
}

/// Variance of the 4-neighbour Laplacian of the green channel, inside [fov].
/// Green carries the most vessel contrast in fundus photos.
double laplacianVariance(Uint8List rgb, Uint8List fov, int width, int height) {
  if (width < 3 || height < 3) return 0;
  var n = 0;
  var sum = 0.0, sumSq = 0.0;
  int g(int x, int y) => rgb[(y * width + x) * 3 + 1];
  for (var y = 1; y < height - 1; y++) {
    for (var x = 1; x < width - 1; x++) {
      if (fov[y * width + x] == 0) continue;
      final lap =
          -4 * g(x, y) + g(x - 1, y) + g(x + 1, y) + g(x, y - 1) + g(x, y + 1);
      sum += lap;
      sumSq += lap * lap;
      n++;
    }
  }
  if (n == 0) return 0;
  final mean = sum / n;
  return sumSq / n - mean * mean;
}

/// RGBA overlay: vessels in [color], opacity rising with confidence, so thin
/// uncertain vessels fade instead of flickering on and off at the threshold.
Uint8List vesselOverlayRgba(
  Float32List prob,
  Uint8List fov, {
  required int r,
  required int g,
  required int b,
  double threshold = 0.5,
}) {
  final out = Uint8List(prob.length * 4);
  final lo = threshold - 0.2;
  for (var i = 0; i < prob.length; i++) {
    final p = prob[i];
    if (fov[i] == 0 || p <= lo) continue;
    final a = ((p - lo) / (1 - lo)).clamp(0.0, 1.0);
    final o = i * 4;
    out[o] = r;
    out[o + 1] = g;
    out[o + 2] = b;
    out[o + 3] = (a * 255).round();
  }
  return out;
}

/// Crop the letterbox box out of a square model output.
Float32List cropBox(
  Float32List full,
  int fullWidth,
  int left,
  int top,
  int width,
  int height,
) {
  final out = Float32List(width * height);
  for (var y = 0; y < height; y++) {
    final src = (top + y) * fullWidth + left;
    out.setRange(y * width, (y + 1) * width, full, src);
  }
  return out;
}
