import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../analysis/application/analyze_controller.dart';
import '../analysis/domain/analysis.dart';

/// Max photo width handed to the model pipeline. The model input is 960 px,
/// so larger photos only cost memory and decode time.
const _maxPickWidth = 2400.0;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: _maxPickWidth,
      imageQuality: 95,
    );
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    ref.read(analyzeControllerProvider.notifier).run(bytes);
    if (context.mounted) context.push(Routes.analyze);
  }

  void _showSourceSheet(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.fromGallery),
              onTap: () {
                Navigator.pop(sheet);
                _pick(context, ref, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.fromCamera),
              onTap: () {
                Navigator.pop(sheet);
                _pick(context, ref, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final history = ref.watch(historyProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          IconButton(
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-analysis'),
        onPressed: () => _showSourceSheet(context, ref),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(l.newAnalysis),
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (items) => items.isEmpty
            ? _Empty(title: l.homeEmptyTitle, body: l.homeEmptyBody)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _HistoryTile(items[i]),
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.remove_red_eye_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile(this.analysis);
  final Analysis analysis;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(
      locale,
    ).add_Hm().format(analysis.createdAt.toLocal());
    final density = NumberFormat.percentPattern(locale)
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;
    final m = analysis.metrics;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.account_tree_outlined),
        title: Text(date),
        subtitle: Text(l.historyDensity(density.format(m.vesselDensity))),
        trailing: m.isLowQuality
            ? Chip(
                label: Text(l.lowQualityTag),
                visualDensity: VisualDensity.compact,
              )
            : const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.result(analysis.id)),
      ),
    );
  }
}
