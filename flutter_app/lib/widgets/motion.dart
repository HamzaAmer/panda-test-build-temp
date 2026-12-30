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
      duration: const Duration(milliseconds: 450),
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
    final delay = Duration(milliseconds: (widget.index.clamp(0, 9)) * 40);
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

/// Hold-to-confirm is ONLY for important/dangerous actions (Hamza
/// correction, 2026-12-30 — supersedes the earlier whole-app hold rule):
/// payment/order confirmation, preliminary-order yes, owner price
/// confirmation, RFQ choose/accept offer, complaint submit, cancel
/// order/return/refund, withdraw, logout, admin approve/reject/suspend
/// (store, employee, document, complaint decision), store delete
/// product, courier task accept, pickup/delivery proof, delivery-failure
/// confirmation, store handover to courier, location-tracking consent.
/// Press and hold while the fill progresses; releasing early cancels and
/// resets. Default hold ~1.8s; account deletion uses 3.0s.
///
/// Everything else is a normal one-tap [PandaTapButton]: add to cart,
/// buy-now navigation, coupon claim/apply, check-in, rating/review
/// submit, RFQ publish/counter-offer, reorder, invite employee,
/// login/OTP, save forms (product/address/profile), filters, price
/// watch/alert, save offers, retry courier search, follow store,
/// request documents/clearer copy, demo simulation buttons, and all
/// cancel/back/close actions.
///
/// TODO(codex): onConfirmed is where the real action is wired
/// (checkout, preliminary acceptance, complaint, approvals, logout,
/// account deletion by anonymization). Keep the hold gate only in front
/// of the important/dangerous list above when wiring; never re-add it
/// to ordinary actions.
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
                color: enabled ? widget.backgroundColor : PandaColors.border,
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
                                PhosphorIcons.check(PhosphorIconsStyle.fill),
                            size: 20,
                            color: widget.foregroundColor,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                progress > 0 && progress < 1
                                    ? 'كمّل الضغط...'
                                    : widget.label,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: widget.foregroundColor,
                                  fontSize: 15,
                                  height: 1.3,
                                  fontWeight: FontWeight.w800,
                                ),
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

/// Normal one-tap primary button (Hamza correction, 2026-12-30): same
/// styling as [HoldToConfirmButton] but a single tap fires [onPressed]
/// immediately. Use for every ordinary action; hold-to-confirm is only
/// for the important/dangerous list documented above.
class PandaTapButton extends StatelessWidget {
  const PandaTapButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = PandaColors.ink,
    this.foregroundColor = Colors.white,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: enabled ? backgroundColor : PandaColors.border,
            borderRadius: BorderRadius.circular(PandaRadius.pill),
          ),
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon ?? PhosphorIcons.check(PhosphorIconsStyle.fill),
                  size: 20,
                  color: foregroundColor,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
