import 'package:flutter/material.dart';

import 'l10n.dart';
import 'screens/additions.dart';
import 'screens/courier_entry.dart';
import 'screens/courier_login.dart';
import 'theme/panda_theme.dart';
import 'widgets/notification_permission.dart';

/// ATLAS Courier app — separate entry/flavor (split architecture,
/// adopted 2026-12-31; courier preview approved by Hamza).
///
/// Courier screens only: route opening, street-scooter login/signup by Libyan
/// phone OTP, approval (documents + vehicle), explicit location
/// consent, then مهامي / مساري / الرسائل / أرباحي. No customer
/// shopping, no store dashboard, no admin, no workspace switcher.
/// One account/backend with the customer app, permissions verified
/// server-side — same phone works across surfaces, but this app is
/// delivery work only. Tasks are scheduled grouped rounds
/// (next-day default); a customer's live map opens only while
/// heading to that customer and closes after their delivery (PRD).
///
/// Run/build: flutter run -t lib/main_courier.dart
///            flutter build ipa -t lib/main_courier.dart
/// UI ONLY for now: demo data, no backend.
void main() {
  runApp(const AtlasCourierApp());
}

enum _Stage { opening, login, approval, consent, app }

class AtlasCourierApp extends StatefulWidget {
  const AtlasCourierApp({super.key});

  @override
  State<AtlasCourierApp> createState() => _AtlasCourierAppState();
}

class _AtlasCourierAppState extends State<AtlasCourierApp> {
  _Stage _stage = _Stage.opening;

  bool _notifAsked = false;

  void _go(_Stage stage) {
    setState(() => _stage = stage);
    // First entry (Agent.md 2027-01-01): native notifications
    // permission prompt as the entry screen appears — approve or
    // decline is respected, nothing blocks either way. The native
    // half (POST_NOTIFICATIONS / UNUserNotificationCenter) is
    // ChatGPT's Swift/Kotlin work; until it registers the channel
    // this fails soft. See widgets/notification_permission.dart.
    if (stage == _Stage.login && !_notifAsked) {
      _notifAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AtlasNotifications.requestIfFirstEntry();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ATLAS Courier',
      debugShowCheckedModeBanner: false,
      theme: pandaTheme(),
      // Bilingual AR/EN chosen in Settings (أرباحي); whole layout
      // flips RTL/LTR and directional arrows mirror (l10n.dart).
      // No remount key: switching language must preserve the courier
      // tab/consent/task state; CourierTabs listens to atlasLanguage.
      builder: (context, child) => ValueListenableBuilder<String>(
        valueListenable: atlasLanguage,
        builder: (_, lang, __) => Directionality(
          textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 340),
        reverseDuration: const Duration(milliseconds: 220),
        switchInCurve: AtlasMotion.ease,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final fade = FadeTransition(opacity: animation, child: child);
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.018),
              end: Offset.zero,
            ).animate(animation),
            child: fade,
          );
        },
        child: switch (_stage) {
          _Stage.opening => CourierOpeningScreen(
              key: const ValueKey('opening'),
              onDone: () => _go(_Stage.login),
            ),
          // PAGE 1 (approved): street scooter scene, choice/phone/OTP,
          // ride-away morph into مهامي; signup rides to approval.
          _Stage.login => CourierLoginPage(
              key: const ValueKey('login'),
              onLoginDone: () => _go(_Stage.app),
              onSignupDone: () => _go(_Stage.approval),
            ),
          _Stage.approval => CourierApprovalScreen(
              key: const ValueKey('approval'),
              onBack: () => _go(_Stage.login),
              onDone: () => _go(_Stage.consent),
            ),
          _Stage.consent => CourierConsentScreen(
              key: const ValueKey('consent'),
              onDone: (_) => _go(_Stage.app),
            ),
          _Stage.app => Scaffold(
              key: const ValueKey('app'),
              body: SafeArea(
                bottom: false,
                child: CourierTabs(
                  onLogout: () => _go(_Stage.login),
                  onDeleteAccount: () => _go(_Stage.login),
                ),
              ),
            ),
        },
      ),
    );
  }
}
