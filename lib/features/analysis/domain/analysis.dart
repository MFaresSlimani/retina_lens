/// One saved analysis. Images are stored separately, encrypted, under [id].
class Analysis {
  const Analysis({
    required this.id,
    required this.createdAt,
    required this.metrics,
    required this.inferenceMs,
    required this.modelName,
    required this.overlayWidth,
    required this.overlayHeight,
  });

  factory Analysis.fromJson(Map<String, dynamic> json) => Analysis(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    metrics: VesselMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
    inferenceMs: json['inferenceMs'] as int,
    modelName: json['modelName'] as String,
    overlayWidth: json['overlayWidth'] as int,
    overlayHeight: json['overlayHeight'] as int,
  );

  final String id;
  final DateTime createdAt;
  final VesselMetrics metrics;
  final int inferenceMs;
  final String modelName;
  final int overlayWidth;
  final int overlayHeight;

  String get photoKey => '$id.photo';
  String get overlayKey => '$id.overlay';
  String get metaKey => '$id.meta';

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'metrics': metrics.toJson(),
    'inferenceMs': inferenceMs,
    'modelName': modelName,
    'overlayWidth': overlayWidth,
    'overlayHeight': overlayHeight,
  };
}

class VesselMetrics {
  const VesselMetrics({
    required this.vesselDensity,
    required this.sharpness,
    required this.fovPixels,
  });

  factory VesselMetrics.fromJson(Map<String, dynamic> json) => VesselMetrics(
    vesselDensity: (json['vesselDensity'] as num).toDouble(),
    sharpness: (json['sharpness'] as num).toDouble(),
    fovPixels: json['fovPixels'] as int,
  );

  /// Share of the visible retina (field of view) labelled as vessel.
  final double vesselDensity;

  /// Variance of the Laplacian of the green channel inside the field of view.
  ///
  /// Blur makes this model lose thin vessels with *more* confidence, not less,
  /// so model uncertainty cannot flag bad photos. Sharpness can: on CHASE_DB1,
  /// clean photos scored 12 to 18, Gaussian-blurred copies 2.4 or below.
  final double sharpness;

  final int fovPixels;

  static const minSharpness = 5.0;

  /// No usable field of view, or too blurry for the density to mean anything.
  bool get isLowQuality => fovPixels == 0 || sharpness < minSharpness;

  Map<String, dynamic> toJson() => {
    'vesselDensity': vesselDensity,
    'sharpness': sharpness,
    'fovPixels': fovPixels,
  };
}
