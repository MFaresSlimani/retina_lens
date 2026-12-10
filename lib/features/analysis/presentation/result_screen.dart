import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../providers.dart';
import '../domain/analysis.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  double _opacity = 0.85;

  Future<void> _delete(Analysis a) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.deleteConfirmTitle),
        content: Text(l.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(historyProvider.notifier).remove(a);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(historyProvider).value ?? const <Analysis>[];
    final analysis = history.where((a) => a.id == widget.id).firstOrNull;
    final images = ref.watch(analysisImagesProvider(widget.id));

    if (analysis == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.notFound)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l.resultTitle),
        actions: [
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(analysis),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: analysis.overlayWidth / analysis.overlayHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: Colors.black,
                child: images.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (img) => img == null
                      ? Center(child: Text(l.notFound))
                      : InteractiveViewer(
                          maxScale: 8,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(img.photo, fit: BoxFit.contain),
                              Opacity(
                                opacity: _opacity,
                                // Smooth upscaling keeps thin vessels readable when zoomed.
                                child: Image.memory(
                                  img.overlay,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.medium,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Text(l.overlayOpacity),
              Expanded(
                child: Slider(
                  key: const Key('overlay-slider'),
                  value: _opacity,
                  onChanged: (v) => setState(() => _opacity = v),
                ),
              ),
            ],
          ),
          if (analysis.metrics.isLowQuality) ...[
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.blur_on),
                title: Text(l.lowQualityTitle),
                subtitle: Text(l.lowQualityBody),
              ),
            ),
            const SizedBox(height: 8),
          ],
          _MetricsCard(analysis: analysis),
          const SizedBox(height: 12),
          Text(
            l.notDiagnosis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({required this.analysis});
  final Analysis analysis;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final pct = NumberFormat.percentPattern(locale)
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;
    final num1 = NumberFormat('0.0', locale);
    final m = analysis.metrics;
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(l.vesselDensity),
            subtitle: Text(l.vesselDensityHelp),
            trailing: Text(
              pct.format(m.vesselDensity),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListTile(
            title: Text(l.sharpness),
            trailing: Text(num1.format(m.sharpness)),
          ),
          ListTile(
            title: Text(l.inferenceTime),
            trailing: Text(l.milliseconds(analysis.inferenceMs)),
          ),
          ListTile(title: Text(l.model), subtitle: Text(analysis.modelName)),
        ],
      ),
    );
  }
}
