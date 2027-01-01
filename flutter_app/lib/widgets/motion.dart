import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../l10n.dart';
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
    final delay = Duration(milliseconds: (widget.index.clamp(0, 8)) * 38);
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
      curve: AtlasMotion.ease,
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

/// Offline/loading -> online/content state morph (equivalent of the
/// DailyFlutterUI offline-to-online switch; frames not claimed):
/// AnimatedSwitcher crossfade + slight slide/scale, keyed by state.
/// Reduced-motion: fade only, shorter. Transform/opacity only.
class AtlasStateSwitcher extends StatelessWidget {
  const AtlasStateSwitcher({super.key, required this.child});

  /// Must carry a distinct [ValueKey] per state.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedSwitcher(
      duration: Duration(milliseconds: reduced ? 160 : 340),
      reverseDuration: Duration(milliseconds: reduced ? 120 : 220),
      switchInCurve: AtlasMotion.ease,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (reduced) return fade;
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(rtl ? -0.035 : 0.035, 0.02),
            end: Offset.zero,
          ).animate(animation),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1).animate(animation),
            child: fade,
          ),
        );
      },
      child: child,
    );
  }
}

/// Splash/entry spring: scale + fade with a gentle overshoot, optional
/// stagger delay. Reduced-motion: fade only.
class SpringEntrance extends StatefulWidget {
  const SpringEntrance(
      {super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<SpringEntrance> createState() => _SpringEntranceState();
}

class _SpringEntranceState extends State<SpringEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _timer = Timer(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    final spring = CurvedAnimation(parent: _c, curve: AtlasMotion.spring);
    return FadeTransition(
      opacity: fade,
      child: reduced
          ? widget.child
          : ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(spring),
              child: widget.child,
            ),
    );
  }
}

/// Status pill morph: label/icon crossfade + slight scale when the
/// status changes (e.g. offline/stale -> live ETA). Same pill styling;
/// reduced-motion fades only.
class StatusPillMorph extends StatelessWidget {
  const StatusPillMorph(
      {super.key, required this.statusKey, required this.child});

  final Object statusKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: reduced ? 140 : 300),
      switchInCurve: AtlasMotion.spring,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: reduced
            ? child
            : ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
                child: child,
              ),
      ),
      child: KeyedSubtree(key: ValueKey(statusKey), child: child),
    );
  }
}

/// Press feedback: scale to 0.97 while held, spring back on release.
/// Transform only; reduced-motion keeps the child still. Wraps any
/// tappable without changing its layout, colour or hit area.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (widget.enabled && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !still ? AtlasMotion.pressScale : 1,
        duration: const Duration(milliseconds: 140),
        curve: AtlasMotion.ease,
        child: widget.child,
      ),
    );
  }
}

/// Counter that counts up once on entrance (points, balance, stats).
/// Tabular figures via [style]; reduced-motion shows the final value.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
  });

  final num value;
  final String prefix;
  final String suffix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text('$prefix${value.round()}$suffix', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text('$prefix${v.round()}$suffix', style: style),
    );
  }
}

/// Success check that draws itself (circle, then tick) — stroke only,
/// same size/colour as the static check-circle it replaces.
class SuccessCheck extends StatefulWidget {
  const SuccessCheck(
      {super.key, this.size = 72, this.color = PandaColors.success});

  final double size;
  final Color color;

  @override
  State<SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<SuccessCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(
            painter: _SuccessCheckPainter(_c.value, widget.color),
          ),
        ),
      );
}

class _SuccessCheckPainter extends CustomPainter {
  _SuccessCheckPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;
    // Circle draws over the first 60%, tick over the rest.
    final circleT = Curves.easeOutCubic.transform((t / 0.6).clamp(0, 1));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * circleT,
      false,
      paint,
    );
    final tickT =
        Curves.easeOutCubic.transform(((t - 0.45) / 0.55).clamp(0, 1));
    if (tickT <= 0) return;
    final a = Offset(size.width * 0.32, size.height * 0.52);
    final b = Offset(size.width * 0.46, size.height * 0.66);
    final c = Offset(size.width * 0.70, size.height * 0.36);
    final path = Path()..moveTo(a.dx, a.dy);
    if (tickT < 0.4) {
      final f = tickT / 0.4;
      path.lineTo(a.dx + (b.dx - a.dx) * f, a.dy + (b.dy - a.dy) * f);
    } else {
      final f = (tickT - 0.4) / 0.6;
      path
        ..lineTo(b.dx, b.dy)
        ..lineTo(b.dx + (c.dx - b.dx) * f, b.dy + (c.dy - b.dy) * f);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SuccessCheckPainter old) =>
      old.t != t || old.color != color;
}

/// Skeleton shimmer: a soft highlight sweeps by transform only (no
/// layout/paint-heavy background animation). Static under reduced-motion.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({super.key, this.radius = PandaRadius.md});

  final double radius;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Container(
        color: PandaColors.softBlue,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return Transform.translate(
                offset: Offset(-w + (_c.value * 2 * w), 0),
                child: Container(
                  width: w,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x00FFFFFF),
                        Color(0x66FFFFFF),
                        Color(0x00FFFFFF),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Subtle expanding ring behind the live courier marker (scale + opacity
/// only). Static under reduced-motion or when [active] is false.
class MarkerPulse extends StatefulWidget {
  const MarkerPulse({
    super.key,
    required this.child,
    this.color = PandaColors.badgeRed,
    this.active = true,
  });

  final Widget child;
  final Color color;
  final bool active;

  @override
  State<MarkerPulse> createState() => _MarkerPulseState();
}

class _MarkerPulseState extends State<MarkerPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final t = Curves.easeOut.transform(_c.value);
            return Opacity(
              opacity: widget.active ? (1 - t) * 0.35 : 0,
              child: Transform.scale(
                scale: 1 + t * 0.9,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: widget.color, width: 2),
                  ),
                ),
              ),
            );
          },
        ),
        widget.child,
      ],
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
    this.hint,
    this.showIcon = true,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onConfirmed;
  final IconData? icon;
  final Duration holdDuration;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color fillColor;
  final double height;

  /// Small pill beside the label (preview .hold .hint: «اضغط مطوّلاً»).
  final String? hint;
  final bool showIcon;
  final Color? borderColor;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// The pointer that started the hold. Moving it (left/right, even
  /// off the button) must NOT cancel — only its release/cancel does
  /// (device bug, 2027-01-01: GestureDetector's onTapCancel fired on
  /// drag). Raw pointer events via [Listener] ignore move/exit.
  int? _activePointer;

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

  void _pointerDown(PointerDownEvent event) {
    if (widget.onConfirmed == null || _activePointer != null) return;
    _activePointer = event.pointer;
    _controller.forward();
  }

  void _pointerEnd(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
  }

  @override
  void didUpdateWidget(HoldToConfirmButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onConfirmed == null && _activePointer != null) {
      _activePointer = null;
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
      hint: tr('اضغط مطولاً للتأكيد، وسيّب باش تلغي'),
      child: PressScale(
        enabled: enabled,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _pointerDown,
          onPointerUp: _pointerEnd,
          onPointerCancel: (e) {
            if (_controller.value < .05) _pointerEnd(e);
          },
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final progress = _controller.value;
              return Container(
                height: widget.height,
                decoration: BoxDecoration(
                  color: enabled
                      ? widget.backgroundColor
                      : widget.backgroundColor.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(PandaRadius.pill),
                  border: widget.borderColor == null
                      ? null
                      : Border.all(color: widget.borderColor!),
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
                            if (widget.showIcon) ...[
                              Icon(
                                widget.icon ??
                                    PhosphorIcons.check(
                                        PhosphorIconsStyle.fill),
                                size: 20,
                                color: widget.foregroundColor,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  widget.label,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: widget.foregroundColor,
                                    fontSize: 15,
                                    height: 1.55,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            if (widget.hint != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 2),
                                decoration: BoxDecoration(
                                  color: widget.foregroundColor
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(widget.hint!,
                                    style: TextStyle(
                                      color: widget.foregroundColor
                                          .withValues(alpha: 0.85),
                                      fontFamily: 'Thmanyah',
                                      fontSize: 12,
                                      height: 1.55,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ),
                            ],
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
      child: PressScale(
        enabled: enabled,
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
                          height: 1.55,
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
      ),
    );
  }
}
