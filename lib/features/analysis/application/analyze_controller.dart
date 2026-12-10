import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers.dart';
import '../domain/analysis.dart';

sealed class AnalyzeState {
  const AnalyzeState();
}

class AnalyzeIdle extends AnalyzeState {
  const AnalyzeIdle();
}

class AnalyzeRunning extends AnalyzeState {
  const AnalyzeRunning(this.photo);
  final Uint8List photo;
}

class AnalyzeDone extends AnalyzeState {
  const AnalyzeDone(this.analysis);
  final Analysis analysis;
}

class AnalyzeFailed extends AnalyzeState {
  const AnalyzeFailed(this.error);
  final Object error;
}

/// Runs one analysis: segment the photo, then save photo, overlay and metrics
/// encrypted. The UI only watches this state.
class AnalyzeController extends Notifier<AnalyzeState> {
  @override
  AnalyzeState build() => const AnalyzeIdle();

  Future<void> run(Uint8List photo, {DateTime? now}) async {
    if (state is AnalyzeRunning) return;
    state = AnalyzeRunning(photo);
    try {
      final segmenter = ref.read(segmenterProvider);
      final result = await segmenter.segment(photo);
      final createdAt = now ?? DateTime.now();
      final analysis = Analysis(
        id: 'a${createdAt.microsecondsSinceEpoch}',
        createdAt: createdAt,
        metrics: result.metrics,
        inferenceMs: result.inferenceMs,
        modelName: segmenter.modelName,
        overlayWidth: result.overlayWidth,
        overlayHeight: result.overlayHeight,
      );
      await ref
          .read(historyProvider.notifier)
          .add(analysis, photo: photo, overlayPng: result.overlayPng);
      state = AnalyzeDone(analysis);
    } catch (e) {
      state = AnalyzeFailed(e);
    }
  }

  void reset() => state = const AnalyzeIdle();
}

final analyzeControllerProvider =
    NotifierProvider<AnalyzeController, AnalyzeState>(AnalyzeController.new);
