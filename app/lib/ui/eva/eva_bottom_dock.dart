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
    final dockBg = isDark ? const Color(0xFF161A22).withValues(alpha: 0.92) : const Color(0xFFFFFEFA);
    final dockBorder = isDark
        ? Colors.white.withValues(alpha: 0.13)
        : const Color(0xFF17191E).withValues(alpha: 0.10);

    return ColoredBox(
      color: isDark ? const Color(0xFF06080C) : tokens.canvasBg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 6, 14, bottomPad > 0 ? bottomPad + 6 : 10),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 368),
            child: EvaChamferBox.all(
              cut: 11,
              color: dockBg,
              borderColor: dockBorder,
              borderWidth: 0.9,
              topHighlight: Colors.white.withValues(alpha: isDark ? 0.15 : 0.90),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.10),
                  blurRadius: 22,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.06),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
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
                      onTap: onSelectHome,
                    ),
                    _slot(
                      isDark: isDark,
                      active: resolvedSlot == 1,
                      label: '對話',
                      icon: Icons.chat_bubble_outline_rounded,
                      activeIcon: Icons.chat_bubble_rounded,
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
    required VoidCallback onTap,
  }) {
    final pillBg = isDark ? const Color(0xFFF2F0E9) : const Color(0xFF17191E);
    final activeFg = isDark ? const Color(0xFF17191E) : Colors.white;
    final idleFg = isDark ? const Color(0xFF9EA6B4) : const Color(0xFF54524C);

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
                ? EvaChamferBox.all(
                    cut: 8,
                    color: pillBg,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (!isDark)
                          const Positioned(
                            left: 7,
                            top: 6,
                            child: SizedBox(
                              width: 3.5,
                              height: 3.5,
                              child: ColoredBox(color: Color(0xFFCB190F)),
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
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                                color: activeFg,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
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
                  child: Icon(Icons.add_rounded, size: 22, color: plusColor),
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
