import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../router.dart';
import '../application/analyze_controller.dart';

/// Shows progress, then replaces itself with the result.
class AnalyzeScreen extends ConsumerWidget {
  const AnalyzeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    ref.listen(analyzeControllerProvider, (_, next) {
      if (next is AnalyzeDone) {
        ref.read(analyzeControllerProvider.notifier).reset();
        context.pushReplacement(Routes.result(next.analysis.id));
      }
    });
    final state = ref.watch(analyzeControllerProvider);
    return Scaffold(
      appBar: AppBar(),
      body: switch (state) {
        AnalyzeRunning(:final photo) => Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: 0.35,
              child: Image.memory(
                photo,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    l.analyzeRunning,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        AnalyzeFailed(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(l.analyzeFailed('$error'), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    ref.read(analyzeControllerProvider.notifier).reset();
                    context.pop();
                  },
                  child: Text(l.back),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
