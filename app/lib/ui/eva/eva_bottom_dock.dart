import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'eva_tactical_kit.dart';
import 'eva_theme.dart';

/// Sealed site-wide 5-slot 45° micro-beveled EVA Tactical Dock (`首頁 / 對話 / ＋ / 指揮部 / 核心`).
/// - Zero vertical dividers between slots; every slot meets >= 48dp touch area.
/// - Uniform 4dp inset chamfered selected keycap (ink-black with 3dp crimson dot on light ceramic;
///   ceramic white #F2F0E9 with dark ink on smoked OLED #161A22).
/// - Center `+` with subtle 4-corner crosshair reticle acts purely as new-chat/cores action trigger.
class EvaBottomChamferBar extends StatelessWidget {
  const EvaBottomChamferBar({
    super.key,
    required this.tokens,
    required this.activeIndex,
    this.activeSlot,
    required this.chatPending,
    required this.hivePending,
    required this.onSelectHome,
    required this.onSelectChat,
    required this.onSelectHive,
    required this.onSelectCores,
    required this.onTapNew,
  });

  final EvaThemeTokens tokens;

  /// Legacy 2-tab index (0=chat, 1=hive). Prefer [activeSlot] (0=home, 1=chat, 2=hive, 3=cores).
  final int activeIndex;
  final int? activeSlot;
  final int chatPending;
  final int hivePending;
  final VoidCallback onSelectHome;
  final VoidCallback onSelectChat;
  final VoidCallback onSelectHive;
  final VoidCallback onSelectCores;
  final VoidCallback onTapNew;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final isDark = tokens.isDark;
    final resolvedSlot = activeSlot ?? (activeIndex == 1 ? 2 : 1);

    return ColoredBox(
      color: isDark ? const Color(0xFF06080C) : tokens.canvasBg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 6, 12, bottomPad > 0 ? bottomPad + 6 : 10),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: EvaChamferBox.all(
              cut: 18,
              gradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF212836), Color(0xFF121721), Color(0xFF0B0E14)],
                    )
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFEFA), Color(0xFFF4F0E6), Color(0xFFE9E3D7)],
                    ),
              borderGradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF7B889F), Color(0xFF2E3647), Color(0xFF525D72)],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFFFFF), Color(0xFFCBC4B6)],
                    ),
              borderWidth: isDark ? 1.3 : 1.35,
              topHighlight: Colors.white.withValues(alpha: isDark ? 0.48 : 1.0),
              innerBevelColor: Colors.white.withValues(alpha: isDark ? 0.09 : 0.85),
              bottomLipColor: isDark ? const Color(0xFF04060A) : const Color(0xFFD3CCC0),
              sheenColor: isDark
                  ? const Color(0xFFB4C8EB).withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.28),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.62 : 0.14),
                  blurRadius: isDark ? 22 : 18,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
              padding: const EdgeInsets.all(5),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    _slot(
                      isDark: isDark,
                      active: resolvedSlot == 0,
                      label: '首頁',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      hasDot: false,
                      edgeLeft: true,
                      onTap: onSelectHome,
                    ),
                    _slot(
                      isDark: isDark,
                      active: resolvedSlot == 1,
                      label: '對話',
                      icon: Icons.textsms_outlined,
                      activeIcon: Icons.textsms_rounded,
                      hasDot: chatPending > 0,
                      onTap: onSelectChat,
                    ),
                    _centerPlus(isDark: isDark),
                    _slot(
                      isDark: isDark,
                      active: resolvedSlot == 2,
                      label: '指揮部',
                      icon: Icons.groups_outlined,
                      activeIcon: Icons.groups_rounded,
                      hasDot: hivePending > 0,
                      onTap: onSelectHive,
                    ),
                    _slot(
                      isDark: isDark,
                      active: resolvedSlot == 3,
                      label: '核心',
                      icon: Icons.hexagon_outlined,
                      activeIcon: Icons.hexagon_rounded,
                      hasDot: false,
                      edgeRight: true,
                      onTap: onSelectCores,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _slot({
    required bool isDark,
    required bool active,
    required String label,
    required IconData icon,
    required IconData activeIcon,
    required bool hasDot,
    bool edgeLeft = false,
    bool edgeRight = false,
    required VoidCallback onTap,
  }) {
    final activeFg = isDark ? const Color(0xFF14171D) : const Color(0xFFFBF9F4);
    final idleFg = isDark ? const Color(0xFFA2ABB9) : const Color(0xFF4F4D47);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          child: SizedBox(
            height: 52,
            child: active
                ? (isDark && edgeLeft
                    ? _SlantedDarkEdgeKeycap(
                        mirrorRight: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(activeIcon, size: 19.5, color: activeFg),
                            const SizedBox(height: 2),
                            Text(
                              label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                                color: activeFg,
                              ),
                            ),
                          ],
                        ),
                      )
                    : isDark && edgeRight
                        ? _SlantedDarkEdgeKeycap(
                            mirrorRight: true,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(activeIcon, size: 19.5, color: activeFg),
                                const SizedBox(height: 2),
                                Text(
                                  label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                    color: activeFg,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : EvaChamferBox(
                            tl: edgeLeft ? 13 : 9,
                            bl: edgeLeft ? 13 : 9,
                            tr: edgeRight ? 13 : 9,
                            br: edgeRight ? 13 : 9,
                            gradient: isDark
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFFEDE8DC), Color(0xFFDCD5C5), Color(0xFFCDC5B3)],
                                  )
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFF2C323E), Color(0xFF171B22), Color(0xFF0E1015)],
                                  ),
                            borderGradient: isDark
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFFFFFFFF), Color(0xFFA8A08F)],
                                  )
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFF566074), Color(0xFF090B0E)],
                                  ),
                            borderWidth: 1.0,
                            topHighlight: Colors.white.withValues(alpha: isDark ? 0.92 : 0.30),
                            innerBevelColor: Colors.white.withValues(alpha: isDark ? 0.45 : 0.10),
                            sheenColor: Colors.white.withValues(alpha: isDark ? 0.22 : 0.08),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Signature glowing slanted crimson LED indicator slash on light active keycap (1:1 velon-01-light-home-v3.png)
                                if (!isDark)
                                  Positioned(
                                    left: 9,
                                    top: 7,
                                    child: CustomPaint(
                                      size: const Size(9, 9),
                                      painter: _CrimsonLedSlashPainter(),
                                    ),
                                  ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(activeIcon, size: 19.5, color: activeFg),
                                    const SizedBox(height: 2),
                                    Text(
                                      label,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.0,
                                        color: activeFg,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(icon, size: 19.5, color: idleFg),
                          if (hasDot)
                            Positioned(
                              right: -3,
                              top: -2,
                              child: Container(
                                width: 5.5,
                                height: 5.5,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFFFF2345) : const Color(0xFFCB190F),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          height: 1.0,
                          color: idleFg,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _centerPlus({required bool isDark}) {
    final plusColor = isDark ? const Color(0xFFF3F4F6) : const Color(0xFFCB190F);
    final reticleColor = isDark
        ? Colors.white.withValues(alpha: 0.24)
        : const Color(0xFF17191E).withValues(alpha: 0.20);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.mediumImpact();
          onTapNew();
        },
        child: Tooltip(
          message: '新建对话 / 作战核心',
          child: SizedBox(
            height: 52,
            child: Center(
              child: CustomPaint(
                painter: _CrosshairReticlePainter(color: reticleColor),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: CustomPaint(
                      size: const Size(18, 18),
                      painter: _SharpPlusPainter(color: plusColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrosshairReticlePainter extends CustomPainter {
  const _CrosshairReticlePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;
    const arm = 5.0;
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, arm)
        ..lineTo(0, 0)
        ..lineTo(arm, 0)
        ..moveTo(w - arm, 0)
        ..lineTo(w, 0)
        ..lineTo(w, arm)
        ..moveTo(w, h - arm)
        ..lineTo(w, h)
        ..lineTo(w - arm, h)
        ..moveTo(arm, h)
        ..lineTo(0, h)
        ..lineTo(0, h - arm),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CrosshairReticlePainter old) => old.color != color;
}

class _CrimsonLedSlashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p0 = Offset(size.width * 0.85, size.height * 0.10);
    final p1 = Offset(size.width * 0.15, size.height * 0.85);
    canvas.drawLine(
      p0,
      p1,
      Paint()
        ..color = const Color(0xFFFF3024).withValues(alpha: 0.72)
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );
    canvas.drawLine(
      p0,
      p1,
      Paint()
        ..color = const Color(0xFFFF5A42)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      p0,
      p1,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CrimsonLedSlashPainter old) => false;
}

/// Crisp vector crosshair `+` matching velon-01-light-home-v3.png & velon-02-dark-cockpit-v5.png 1:1.
class _SharpPlusPainter extends CustomPainter {
  const _SharpPlusPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.square;
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, 1), Offset(cx, size.height - 1), p);
    canvas.drawLine(Offset(1, cy), Offset(size.width - 1, cy), p);
  }

  @override
  bool shouldRepaint(covariant _SharpPlusPainter old) => old.color != color;
}

/// Precision parallelogram cockpit active keycap matching velon-02-dark-cockpit-v5.png 1:1
/// (both left and right edges angled cleanly so it fits flush into the chamfered gunmetal dock).
class _SlantedDarkEdgeKeycap extends StatelessWidget {
  const _SlantedDarkEdgeKeycap({required this.mirrorRight, required this.child});

  final bool mirrorRight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SlantedKeycapPainter(mirrorRight: mirrorRight),
      child: child,
    );
  }
}

class _SlantedKeycapPainter extends CustomPainter {
  const _SlantedKeycapPainter({required this.mirrorRight});

  final bool mirrorRight;

  Path _buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    const slant = 12.0;
    const c = 4.0;
    if (!mirrorRight) {
      // Left edge slanted matching dock left bevel (`/`), right edge parallel (`\`)
      return Path()
        ..moveTo(slant + c, 0)
        ..lineTo(w - c, 0)
        ..lineTo(w, c)
        ..lineTo(w - slant * 0.72, h - c)
        ..lineTo(w - slant * 0.72 - c, h)
        ..lineTo(c, h)
        ..lineTo(0, h - c)
        ..lineTo(slant, c)
        ..close();
    } else {
      return Path()
        ..moveTo(c, 0)
        ..lineTo(w - slant - c, 0)
        ..lineTo(w - slant, c)
        ..lineTo(w, h - c)
        ..lineTo(w - c, h)
        ..lineTo(slant * 0.72 + c, h)
        ..lineTo(slant * 0.72, h - c)
        ..lineTo(0, c)
        ..close();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEDE8DC), Color(0xFFDCD5C5), Color(0xFFCBC3B0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFF9F9786)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _SlantedKeycapPainter old) => old.mirrorRight != mirrorRight;
}
