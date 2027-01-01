import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'l10n.dart';
import 'screens/auth_flow.dart';
import 'screens/splash_ad.dart';
import 'theme/panda_theme.dart';

/// ATLAS customer app — separate entry/flavor (split architecture,
/// adopted 2026-12-31; customer preview approved literally by Hamza).
///
/// Customer screens only: no admin, no store dashboard, no courier
/// workspace, no workspace switcher. The courier app is a separate
/// Flutter app; store and admin are web panels. One account/backend,
/// permissions verified server-side (RLS) — same phone/email works
/// across surfaces, but this app is shopping only.
///
/// Run/build: flutter run -t lib/main_customer.dart
///            flutter build ipa -t lib/main_customer.dart
/// UI ONLY for now: demo data, no backend, no real payment.
void main() {
  runApp(const AtlasCustomerApp());
}

class AtlasCustomerApp extends StatefulWidget {
  const AtlasCustomerApp({super.key});

  @override
  State<AtlasCustomerApp> createState() => _AtlasCustomerAppState();
}

class _AtlasCustomerAppState extends State<AtlasCustomerApp> {
  int _stage = 0; // 0 bag opening, 1 auth choice, 2 customer app

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ATLAS',
      debugShowCheckedModeBanner: false,
      theme: pandaTheme(),
      // Bilingual AR/EN chosen in Settings; whole layout flips RTL/LTR
      // and directional arrows mirror with the language (l10n.dart).
      builder: (context, child) => ValueListenableBuilder<String>(
        valueListenable: atlasLanguage,
        builder: (_, lang, __) => Directionality(
          textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
          child: KeyedSubtree(
              key: ValueKey(lang), child: child ?? const SizedBox.shrink()),
        ),
      ),
      // Entry stages crossfade only (preview .splash/.welcome opacity
      // .34s): the brand block must not slide between splash and the
      // choice screen — it lands at top:84 in both, with no jump.
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 340),
        reverseDuration: const Duration(milliseconds: 220),
        switchInCurve: AtlasMotion.ease,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: switch (_stage) {
          0 => SplashAd(
              key: const ValueKey('splash'),
              onDone: () => setState(() => _stage = 1)),
          1 => AuthChoiceScreen(
              key: const ValueKey('auth'),
              onDone: () => setState(() => _stage = 2)),
          _ => const AppShell(key: ValueKey('app')),
        },
      ),
    );
  }
}
