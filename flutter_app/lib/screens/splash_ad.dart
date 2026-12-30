import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/panda_theme.dart';
import '../widgets/motion.dart';
import 'auth_flow.dart';

/// ATLAS splash (approved preview): shopping-bag icon + أطلس wordmark,
/// gradient deep->ink, ~1.7s, no ad, no skip, no start-shopping gate.
class SplashAd extends StatefulWidget {
  const SplashAd({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<SplashAd> createState() => _SplashAdState();
}

class _SplashAdState extends State<SplashAd> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1700), widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PandaColors.deep, PandaColors.ink])),
        child: Center(
            child: StaggeredEntrance(
                index: 0,
                child: Column(children: [
                  const AtlasBagIcon(size: 132),
                  const SizedBox(height: 24),
                  const AtlasWordmark(size: 58),
                  const SizedBox(height: 36),
                  SizedBox(
                      width: 120,
                      child: LinearProgressIndicator(
                          color: PandaColors.sky,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          borderRadius:
                              BorderRadius.circular(PandaRadius.pill))),
                ]))),
      ),
    );
  }
}
