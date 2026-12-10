import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.deleteAllData),
        content: Text(l.deleteAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(d).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(historyProvider.notifier).removeAll();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.deleteAllDone)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).value?.languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          _Header(l.language),
          RadioGroup<String?>(
            groupValue: current,
            onChanged: (v) => ref
                .read(localeProvider.notifier)
                .set(v == null ? null : Locale(v)),
            child: Column(
              children: [
                RadioListTile<String?>(
                  value: null,
                  title: Text(l.languageSystem),
                ),
                RadioListTile<String?>(
                  value: 'en',
                  title: Text(l.languageEnglish),
                ),
                RadioListTile<String?>(
                  value: 'de',
                  title: Text(l.languageGerman),
                ),
              ],
            ),
          ),
          _Header(l.privacy),
          ListTile(
            key: const Key('delete-all'),
            leading: Icon(
              Icons.delete_forever_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(l.deleteAllData),
            onTap: () => _deleteAll(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.undo),
            title: Text(l.withdrawConsent),
            onTap: () => ref.read(consentProvider.notifier).withdraw(),
          ),
          _Header(l.aboutModel),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(l.aboutModelBody),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
