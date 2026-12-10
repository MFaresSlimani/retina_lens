import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:fundus_preprocess/fundus_preprocess.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/analysis.dart';
import '../domain/vessel_analysis.dart';

/// What one run of the model produces.
class Segmentation {
  const Segmentation({
    required this.overlayPng,
    required this.overlayWidth,
    required this.overlayHeight,
    required this.metrics,
    required this.inferenceMs,
  });

  /// RGBA PNG with the same aspect ratio as the photo, to draw on top of it.
  final Uint8List overlayPng;
  final int overlayWidth;
  final int overlayHeight;
  final VesselMetrics metrics;
  final int inferenceMs;
}

abstract interface class VesselSegmenter {
  String get modelName;
  Future<Segmentation> segment(Uint8List photoBytes);
}

/// Runs the TFLite model in a background isolate.
///
/// The model (49 MB) is copied from assets to app storage once, then each
/// isolate opens it from disk. That avoids shipping 49 MB through an isolate
/// port and keeps the UI thread free during the 1 to 3 s of inference.
class TfliteVesselSegmenter implements VesselSegmenter {
  TfliteVesselSegmenter({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const modelAsset = 'assets/models/retina_vessels_r34_float16.tflite';
  static const specAsset = 'assets/models/preprocess_spec.json';

  final AssetBundle _bundle;
  String? _modelPath;
  String? _specJson;

  @override
  String get modelName => 'U-Net ResNet-34, CHASE_DB1 (fp16)';

  Future<String> _ensureModelFile() async {
    if (_modelPath != null) return _modelPath!;
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/retina_vessels_r34_float16.tflite');
    final data = await _bundle.load(modelAsset);
    if (!await file.exists() || await file.length() != data.lengthInBytes) {
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    return _modelPath = file.path;
  }

  @override
  Future<Segmentation> segment(Uint8List photoBytes) async {
    final modelPath = await _ensureModelFile();
    final specJson = _specJson ??= await _bundle.loadString(specAsset);
    return Isolate.run(() => runSegmentation(modelPath, specJson, photoBytes));
  }
}

/// Top-level so it can run in an isolate. Public for integration tests.
Segmentation runSegmentation(
  String modelPath,
  String specJson,
  Uint8List photoBytes,
) {
  final spec = PreprocessSpec.parse(specJson);
  final photo = decodeUpright(photoBytes);
  final boxed = letterbox(photo, spec);
  final box = boxed.box;
  final tensor = normalize(boxed.image, spec);

  final interpreter = Interpreter.fromFile(
    File(modelPath),
    options: InterpreterOptions()..threads = 4,
  );
  try {
    interpreter.allocateTensors();
    final sw = Stopwatch()..start();
    interpreter.getInputTensor(0).data = tensor.buffer.asUint8List();
    interpreter.invoke();
    sw.stop();
    final out = interpreter.getOutputTensor(0).data;
    final full = Float32List.sublistView(Uint8List.fromList(out));

    // Work only on the part of the canvas that holds the photo.
    final prob = cropBox(
      full,
      spec.width,
      box.left,
      box.top,
      box.width,
      box.height,
    );
    final boxedRgb = _cropRgb(boxed.image, box);
    final fov = fieldOfView(boxedRgb, box.width, box.height);
    final metrics = computeMetrics(
      prob,
      fov,
      boxedRgb,
      box.width,
      box.height,
      threshold: spec.threshold,
    );

    const c = AppTheme.vesselColor;
    final rgba = vesselOverlayRgba(
      prob,
      fov,
      r: (c.r * 255).round(),
      g: (c.g * 255).round(),
      b: (c.b * 255).round(),
      threshold: spec.threshold,
    );
    final overlay = img.Image.fromBytes(
      width: box.width,
      height: box.height,
      bytes: rgba.buffer,
      numChannels: 4,
    );
    return Segmentation(
      overlayPng: img.encodePng(overlay),
      overlayWidth: box.width,
      overlayHeight: box.height,
      metrics: metrics,
      inferenceMs: sw.elapsedMilliseconds,
    );
  } finally {
    interpreter.close();
  }
}

/// Decode and apply EXIF orientation, so phone photos are not sideways.
RgbImage decodeUpright(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Unsupported or corrupt image');
  }
  final upright = img.bakeOrientation(decoded);
  final rgb = upright.convert(format: img.Format.uint8, numChannels: 3);
  return RgbImage(
    rgb.width,
    rgb.height,
    Uint8List.fromList(rgb.getBytes(order: img.ChannelOrder.rgb)),
  );
}

Uint8List _cropRgb(RgbImage canvas, LetterboxBox box) {
  final out = Uint8List(box.width * box.height * 3);
  for (var y = 0; y < box.height; y++) {
    final src = ((box.top + y) * canvas.width + box.left) * 3;
    out.setRange(y * box.width * 3, (y + 1) * box.width * 3, canvas.data, src);
  }
  return out;
}
