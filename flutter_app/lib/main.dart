import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'screens/auth_flow.dart';
import 'screens/splash_ad.dart';
import 'theme/panda_theme.dart';

/// ATLAS platform — Flutter UI (Android + iOS), one codebase.
/// UI ONLY: demo data, no backend, no real payment.
/// Codex wires Supabase/backend per README.md "Backend wiring map".
void main() {
  runApp(const PandaApp());
}

class PandaApp extends StatefulWidget {
  const PandaApp({super.key});

  @override
  State<PandaApp> createState() => _PandaAppState();
}

class _PandaAppState extends State<PandaApp> {
  int _stage = 0; // 0 splash, 1 auth choice, 2 app

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ATLAS',
      debugShowCheckedModeBanner: false,
      theme: pandaTheme(),
      // Arabic RTL everywhere; light Libyan dialect for customer copy.
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: switch (_stage) {
        0 => SplashAd(onDone: () => setState(() => _stage = 1)),
        1 => AuthChoiceScreen(onDone: () => setState(() => _stage = 2)),
        _ => const AppShell(),
      },
    );
  }
}
