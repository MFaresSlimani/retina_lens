import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/analysis/presentation/analyze_screen.dart';
import 'features/analysis/presentation/result_screen.dart';
import 'features/consent/consent_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'providers.dart';

abstract final class Routes {
  static const consent = '/consent';
  static const home = '/';
  static const analyze = '/analyze';
  static const settings = '/settings';
  static String result(String id) => '/result/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects when consent changes, without rebuilding the router.
  final consentChanged = ValueNotifier<int>(0);
  ref.listen(consentProvider, (_, _) => consentChanged.value++);
  ref.onDispose(consentChanged.dispose);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: consentChanged,
    redirect: (context, state) {
      final consent = ref.read(consentProvider);
      if (consent.isLoading) return null;
      final ok = consent.value ?? false;
      final atConsent = state.matchedLocation == Routes.consent;
      if (!ok && !atConsent) return Routes.consent;
      if (ok && atConsent) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.consent, builder: (_, _) => const ConsentScreen()),
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(path: Routes.analyze, builder: (_, _) => const AnalyzeScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/result/:id',
        builder: (_, state) => ResultScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
});
