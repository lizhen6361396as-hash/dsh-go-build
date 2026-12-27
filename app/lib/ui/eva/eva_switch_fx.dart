import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../state/eva_ui_state.dart' show EvaSwitchFx;

/// Duration of each page-switch effect.
Duration evaSwitchFxDuration(EvaSwitchFx fx) => switch (fx) {
  EvaSwitchFx.slide => const Duration(milliseconds: 380),
  EvaSwitchFx.fade => const Duration(milliseconds: 280),
  EvaSwitchFx.zoom => const Duration(milliseconds: 340),
  EvaSwitchFx.glitch => const Duration(milliseconds: 260),
  EvaSwitchFx.none => const Duration(milliseconds: 1),
};

/// Applies [fx] to [child] at progress [t] (0 → 1).
Widget evaApplySwitchFx(
  EvaSwitchFx fx,
  double t,
  Widget child, {
  Color accent = const Color(0xFFCB190F),
}) {
  final raw = t.clamp(0.0, 1.0);
  final e = Curves.easeOutCubic.transform(raw);
  return switch (fx) {
    EvaSwitchFx.none => child,
    EvaSwitchFx.fade => Opacity(opacity: e, child: child),
    EvaSwitchFx.slide => Opacity(
      opacity: e,
      child: Transform.translate(offset: Offset(34 * (1 - e), 0), child: child),
    ),
    EvaSwitchFx.zoom => Opacity(
      opacity: e,
      child: Transform.scale(scale: 0.93 + 0.07 * e, child: child),
    ),
    EvaSwitchFx.glitch => _EvaGlitchFx(t: raw, accent: accent, child: child),
  };
}

/// Transition builder for [AnimatedSwitcher] / [PageRouteBuilder].
Widget evaBuildSwitchFx(
  BuildContext context,
  EvaSwitchFx fx,
  Widget child,
  Animation<double> animation, {
  Color accent = const Color(0xFFCB190F),
}) {
  if (fx == EvaSwitchFx.none) return child;
  return AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, c) => evaApplySwitchFx(fx, animation.value, c!, accent: accent),
  );
}

/// A page route whose enter/exit uses the selected EVA switch effect.
PageRoute<void> evaSwitchFxRoute({
  required EvaSwitchFx fx,
  required WidgetBuilder builder,
  Color accent = const Color(0xFFCB190F),
}) {
  final d = evaSwitchFxDuration(fx);
  return PageRouteBuilder<void>(
    transitionDuration: d,
    reverseTransitionDuration: d,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        evaBuildSwitchFx(context, fx, child, animation, accent: accent),
  );
}

/// Replays the switch effect whenever [active] turns true (used for tab pages
/// kept alive by an [IndexedStack]).
class EvaSwitchFxReveal extends StatefulWidget {
  const EvaSwitchFxReveal({
    super.key,
    required this.fx,
    required this.active,
    required this.child,
    this.accent = const Color(0xFFCB190F),
  });

  final EvaSwitchFx fx;
  final bool active;
  final Widget child;
  final Color accent;

  @override
  State<EvaSwitchFxReveal> createState() => _EvaSwitchFxRevealState();
}

class _EvaSwitchFxRevealState extends State<EvaSwitchFxReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: evaSwitchFxDuration(widget.fx), value: 1.0);
  }

  @override
  void didUpdateWidget(covariant EvaSwitchFxReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _c.duration = evaSwitchFxDuration(widget.fx);
    if (widget.active && (!oldWidget.active || oldWidget.fx != widget.fx)) {
      if (widget.fx == EvaSwitchFx.none) {
        _c.value = 1.0;
      } else {
        _c.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => evaApplySwitchFx(widget.fx, _c.value, child!, accent: widget.accent),
    );
  }
}

class _EvaGlitchFx extends StatelessWidget {
  const _EvaGlitchFx({required this.t, required this.accent, required this.child});

  final double t;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final e = Curves.easeOutCubic.transform(t);
    final k = 1 - t;
    if (k <= 0.001) return child;
    final jitter = (math.sin(t * 95) * 2.4 + math.sin(t * 41) * 1.6) * k;
    return Opacity(
      opacity: (0.35 + 0.65 * e).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(jitter, 0),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _EvaGlitchBarsPainter(t: t, accent: accent)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvaGlitchBarsPainter extends CustomPainter {
  const _EvaGlitchBarsPainter({required this.t, required this.accent});

  final double t;
  final Color accent;

  static double _rand(int n) {
    final x = math.sin(n * 12.9898 + 4.1414) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final frame = (t * 9).floor();
    final k = (1 - t).clamp(0.0, 1.0);
    for (var i = 0; i < 5; i++) {
      final r = _rand(frame * 13 + i * 5 + 1);
      if (r > 0.72) continue;
      final y = _rand(frame * 7 + i * 3 + 2) * size.height;
      final h = 1.5 + _rand(frame * 5 + i * 11 + 3) * size.height * 0.025;
      final color = i.isEven
          ? const Color(0xFFFFFFFF).withValues(alpha: 0.16 * k)
          : accent.withValues(alpha: 0.20 * k);
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, h), Paint()..color = color);
    }
    if (t < 0.6) {
      final y = (t / 0.6) * size.height;
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 1.2),
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35 * (1 - t / 0.6)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EvaGlitchBarsPainter old) => old.t != t || old.accent != accent;
}
