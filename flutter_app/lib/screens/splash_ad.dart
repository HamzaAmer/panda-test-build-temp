import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';

/// Skippable intro ad (labelled إعلان, counter, skip).
/// TODO(codex): intro ads are scheduled/reviewed server-side with a
/// daily cap per user (db plan); never block entry.
class SplashAd extends StatefulWidget {
  const SplashAd({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashAd> createState() => _SplashAdState();
}

class _SplashAdState extends State<SplashAd> {
  int _secondsLeft = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        _finish();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _finish() {
    _timer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PandaColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: PandaColors.sky,
                      borderRadius: BorderRadius.circular(PandaRadius.pill),
                    ),
                    child: const Text('إعلان',
                        style: TextStyle(
                            color: PandaColors.ink,
                            fontWeight: FontWeight.w800)),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _finish,
                    icon: Icon(PhosphorIcons.x(), color: Colors.white),
                    label: Text('تخطي ($_secondsLeft)',
                        style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              const Spacer(),
              Icon(PhosphorIcons.pawPrint(PhosphorIconsStyle.fill),
                  size: 110, color: PandaColors.sky),
              const SizedBox(height: 20),
              const Text(
                'PANDA',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'تسوق وتوصيل سريع في ليبيا، من متاجر موثّقة\n'
                'والمتجر يجهز طلبك والمندوب يستلمه منه طول',
                textAlign: TextAlign.center,
                style: TextStyle(color: PandaColors.sky, fontSize: 17),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: PandaColors.sky,
                    foregroundColor: PandaColors.ink,
                  ),
                  onPressed: _finish,
                  child: const Text('ابدأ التسوق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
