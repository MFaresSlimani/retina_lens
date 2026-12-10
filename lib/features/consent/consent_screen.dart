import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Icon(
              Icons.visibility_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(l.consentTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(l.consentIntro, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            _Point(icon: Icons.phone_android, text: l.consentOnDevice),
            _Point(icon: Icons.lock_outline, text: l.consentEncrypted),
            _Point(
              icon: Icons.medical_information_outlined,
              text: l.consentNotMedical,
              emphasize: true,
            ),
            _Point(icon: Icons.delete_outline, text: l.consentDelete),
            const SizedBox(height: 16),
            CheckboxListTile(
              key: const Key('consent-checkbox'),
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
              title: Text(l.consentCheckbox),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('consent-accept'),
              onPressed: _understood
                  ? () => ref.read(consentProvider.notifier).accept()
                  : null,
              child: Text(l.consentAccept),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({
    required this.icon,
    required this.text,
    this.emphasize = false,
  });
  final IconData icon;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: emphasize
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: emphasize ? FontWeight.w600 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
