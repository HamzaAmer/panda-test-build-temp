import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'screens/splash_ad.dart';
import 'theme/panda_theme.dart';

/// PANDA platform — Flutter UI (Android + iOS), one codebase.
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
  bool _introDone = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PANDA',
      debugShowCheckedModeBanner: false,
      theme: pandaTheme(),
      // Arabic RTL everywhere; light Libyan dialect for customer copy.
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: _introDone
          ? const AppShell()
          : SplashAd(onDone: () => setState(() => _introDone = true)),
    );
  }
}
