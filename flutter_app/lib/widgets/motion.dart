import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/panda_theme.dart';

/// Professional motion, app-wide (Hamza, 2026-12-30): tasteful staggered
/// fade/rise entrances, correct curves, short durations, and respect for
/// reduced-motion. No enlargement, no pulse loops, no centre flash
/// (DESIGN.md).
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  /// Position in the group; delay grows gently and is capped.
  final int index;
  final Widget child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final delay = Duration(milliseconds: (widget.index.clamp(0, 8)) * 45);
    _timer = Timer(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

/// Every confirmation in the app is hold-to-confirm (Hamza, 2026-12-30):
/// press and hold while the fill progresses; releasing early cancels and
/// resets. Default hold ~1.8s (slowed at Hamza request 2026-12-30,
/// felt too fast); destructive actions (account deletion) use 3.0s. Cancel/back actions stay ordinary taps.
///
/// TODO(codex): onConfirmed is where the real action is wired
/// (checkout, preliminary acceptance, complaint, approvals, logout,
/// account deletion by anonymization). Keep the hold gate in front of
/// every confirmation when wiring.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.icon,
    this.holdDuration = const Duration(milliseconds: 1800),
    this.backgroundColor = PandaColors.ink,
    this.foregroundColor = Colors.white,
    this.fillColor = PandaColors.deep,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onConfirmed;
  final IconData? icon;
  final Duration holdDuration;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color fillColor;
  final double height;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onConfirmed?.call();
          _controller.reset();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    if (widget.onConfirmed == null) return;
    _controller.forward();
  }

  void _cancel() {
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onConfirmed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      hint: 'اضغط مطولاً للتأكيد، وسيّب باش تلغي',
      child: GestureDetector(
        onTapDown: (_) => _start(),
        onTapUp: (_) => _cancel(),
        onTapCancel: _cancel,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final progress = _controller.value;
            return Container(
              height: widget.height,
              decoration: BoxDecoration(
                color: enabled
                    ? widget.backgroundColor
                    : PandaColors.border,
                borderRadius: BorderRadius.circular(PandaRadius.pill),
              ),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: constraints.maxWidth * progress,
                    child: Container(color: widget.fillColor),
                  ),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.icon ??
                              PhosphorIcons.check(
                                  PhosphorIconsStyle.fill),
                          size: 20,
                          color: widget.foregroundColor,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            progress > 0 && progress < 1
                                ? 'كمّل الضغط...'
                                : widget.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.foregroundColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
