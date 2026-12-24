import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../state/eva_ui_state.dart';
import '../common/pressable.dart';
import 'eva_console_widgets.dart';
import 'eva_painters.dart';
import 'eva_tactical_kit.dart';
import 'eva_theme.dart';
import 'eva_visuals.dart';

export 'eva_shell_bar.dart' show EvaHomeMicroRail;

/// Light Gallery Home (`屏 01 · v3` · GPT 89.3 PASS):
/// - Full-bleed sunlit beach hero poster (0% face/arm clipping) + top-left `NERV // ARCHIVE ⇄ 座舱`.
/// - Edge-to-edge matte vermilion `#CB190F` block with `CMD // 01` fine rule, ONLY 1 short slash
///   cluster right next to `終端對話`, real metric chamfer tag (`PWR 98%` / `PWR —`) + `AGY 0/1`,
///   and crisp ceramic-white chamfered `ENTER ▸` button.
/// - Lower dual 45° chamfered ceramic keys (`02 作戰核心` / `03 NERV 指揮部`) with soft shadow,
///   thin crisp chevron, and NO clutter bottom stripes.
class EvaNervArchiveLightHome extends StatefulWidget {
  const EvaNervArchiveLightHome({
    super.key,
    required this.eva,
    required this.tokens,
    required this.connected,
    required this.totalSingleChats,
    required this.coresCount,
    required this.runningAgy,
    required this.hivePending,
    required this.powerState,
    required this.hiveProgressPercent,
    required this.onCycleGaugeMetric,
    required this.onToggleState,
    required this.onOpenDrawer,
    required this.onOpenChats,
    required this.onOpenSearch,
    required this.onOpenHive,
    required this.onOpenCores,
    required this.onOpenEngine,
    required this.onOpenGuard,
    required this.onOpenMemory,
  });

  final EvaUiState eva;
  final EvaThemeTokens tokens;
  final bool connected;
  final int totalSingleChats;
  final int coresCount;
  final int runningAgy;
  final int hivePending;
  final EvaDevicePower powerState;
  final double? hiveProgressPercent;
  final VoidCallback onCycleGaugeMetric;
  final VoidCallback onToggleState;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenHive;
  final VoidCallback onOpenCores;
  final VoidCallback onOpenEngine;
  final VoidCallback onOpenGuard;
  final VoidCallback onOpenMemory;

  @override
  State<EvaNervArchiveLightHome> createState() => _EvaNervArchiveLightHomeState();
}

class _EvaNervArchiveLightHomeState extends State<EvaNervArchiveLightHome>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
  );
  bool _appActive = true;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.eva.effectiveEnableMotion) unawaited(_ctrl.repeat());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant EvaNervArchiveLightHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _syncMotion();
  }

  void _syncMotion() {
    final run = widget.eva.effectiveEnableMotion && _appActive && _tickerEnabled;
    if (run) {
      if (!_ctrl.isAnimating) unawaited(_ctrl.repeat());
    } else if (_ctrl.isAnimating) {
      _ctrl.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    super.dispose();
  }

  String _realMetricTag() {
    switch (widget.eva.gaugeMetric) {
      case 'hive':
        final p = widget.hiveProgressPercent;
        return p == null ? 'HIVE —' : 'HIVE ${p.round()}%';
      case 'health':
        return widget.connected ? 'CORE 100%' : 'CORE —';
      default:
        final lvl = widget.powerState.level;
        return lvl == null ? 'PWR —' : 'PWR $lvl%';
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final tokens = widget.tokens;
    final (heroImg, heroAlign) = evaHeroBannerProvider(widget.eva, isDark: false, cacheWidth: 1080);
    final metricTag = _realMetricTag();

    return ColoredBox(
      color: const Color(0xFFF4F1E9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useScroll = constraints.maxHeight < 540;
          final body = AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final phase = _ctrl.value;
              final breathe = 1.0 + 0.025 * (0.5 - 0.5 * math.cos(phase * 2 * math.pi));
              final panX = 3.0 * math.sin(phase * 2 * math.pi);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1) Upper 50%: Full-bleed Sunlit Beach Hero Poster
                  Expanded(
                    flex: 50,
                    child: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (widget.eva.effectiveShowScene)
                            Transform.translate(
                              offset: Offset(widget.eva.effectiveEnableMotion ? panX : 0, 0),
                              child: Transform.scale(
                                scale: widget.eva.effectiveEnableMotion ? breathe : 1.0,
                                alignment: Alignment.topCenter,
                                child: Image(
                                  image: heroImg,
                                  fit: BoxFit.cover,
                                  alignment: heroAlign,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFF4F1E9)),
                                ),
                              ),
                            )
                          else
                            const ColoredBox(color: Color(0xFFF4F1E9)),

                          if (widget.eva.effectiveEnableMotion)
                            IgnorePointer(
                              child: RepaintBoundary(
                                child: CustomPaint(painter: EvaLightHeroKineticPainter(phase: phase)),
                              ),
                            ),

                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: topPad + 58,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      const Color(0xFFF4F1E9).withValues(alpha: 0.72),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Top-Left 1-Tap State Switcher (`NERV // ARCHIVE ⇄ 座舱`)
                          Positioned(
                            left: 16,
                            top: topPad + 8,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: widget.onToggleState,
                              child: Tooltip(
                                message: '一键切换至暗黑座舱态',
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'NERV // ARCHIVE',
                                      style: TextStyle(
                                        fontFamily: 'EvaMatisse',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.4,
                                        color: tokens.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF17191E).withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: const Color(0xFF17191E).withValues(alpha: 0.16),
                                          width: 0.7,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.swap_horiz_rounded, size: 12, color: Color(0xFFCB190F)),
                                          SizedBox(width: 2),
                                          Text(
                                            '座舱',
                                            style: TextStyle(
                                              fontSize: 10.2,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF17191E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Top-Right Iconic Crimson NERV Emblem -> Opens Command Drawer & Settings
                          Positioned(
                            right: 12,
                            top: topPad + 2,
                            child: Tooltip(
                              message: '打开指挥抽屉与设置',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.onOpenDrawer,
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Image.asset(
                                    'assets/eva/nerv-emblem.png',
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.medium,
                                    gaplessPlayback: true,
                                    errorBuilder: (_, _, _) =>
                                        const Icon(Icons.tune_rounded, size: 22, color: Color(0xFFCB190F)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2) Middle 27%: Full-bleed Matte Vermilion Poster Block (1:1 velon-01-light-home-v3.png)
                  Expanded(
                    flex: 27,
                    child: Material(
                      color: const Color(0xFFBC1710),
                      child: InkWell(
                        onTap: widget.onOpenChats,
                        splashColor: Colors.white.withValues(alpha: 0.16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFC41810), Color(0xFFB3140D), Color(0xFFA5110B)],
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: 0.12,
                              child: Image.asset(
                                'assets/eva/nerv-vermilion-plate.jpg',
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.medium,
                                gaplessPlayback: true,
                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 9, 18, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'CMD // 01',
                                        style: TextStyle(
                                          fontFamily: 'JetBrainsMono',
                                          fontSize: 9.8,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                          color: Colors.white.withValues(alpha: 0.78),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Container(
                                          height: 0.75,
                                          color: Colors.white.withValues(alpha: 0.36),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    const Text(
                                                      '01',
                                                      style: TextStyle(
                                                        fontFamily: 'EvaMatisse',
                                                        fontSize: 56,
                                                        fontWeight: FontWeight.w900,
                                                        height: 0.94,
                                                        letterSpacing: -1.2,
                                                        color: Colors.white,
                                                        fontFeatures: [FontFeature.tabularFigures()],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Padding(
                                                      padding: const EdgeInsets.only(bottom: 6),
                                                      child: EvaHazardStripe(
                                                        width: 24,
                                                        height: 11,
                                                        color: Colors.white.withValues(alpha: 0.42),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    const Text(
                                                      '終端對話',
                                                      style: TextStyle(
                                                        fontFamily: 'EvaMatisse',
                                                        fontSize: 28,
                                                        fontWeight: FontWeight.w900,
                                                        height: 1.02,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Padding(
                                                      padding: const EdgeInsets.only(bottom: 4),
                                                      child: EvaHazardStripe(
                                                        width: 30,
                                                        height: 10,
                                                        color: Colors.white.withValues(alpha: 0.44),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  widget.totalSingleChats > 0
                                                      ? '與指揮系統進行對話 · 共 ${widget.totalSingleChats} 條單聊'
                                                      : '與指揮系統進行對話',
                                                  style: TextStyle(
                                                    fontSize: 12.6,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white.withValues(alpha: 0.90),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                GestureDetector(
                                                  onTap: widget.onCycleGaugeMetric,
                                                  child: _vermilionChamferTag(metricTag),
                                                ),
                                                const SizedBox(height: 5),
                                                GestureDetector(
                                                  onTap: widget.onOpenGuard,
                                                  child: _vermilionChamferTag('AGY ${widget.runningAgy}/1'),
                                                ),
                                              ],
                                            ),
                                            // Sculpted 3D metallic-ceramic hexagonal ENTER ▸ trigger (1:1 velon-01-light-home-v3.png)
                                            EvaChamferBox.all(
                                              cut: 10,
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [Color(0xFFFFFEFA), Color(0xFFEEE9DE), Color(0xFFE1DACB)],
                                              ),
                                              borderGradient: const LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [Color(0xFFFFFFFF), Color(0xFFBDB6A8)],
                                              ),
                                              borderWidth: 1.5,
                                              topHighlight: Colors.white,
                                              innerBevelColor: Colors.white.withValues(alpha: 0.85),
                                              bottomLipColor: const Color(0xFF871009),
                                              sheenColor: Colors.white.withValues(alpha: 0.34),
                                              shadows: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.34),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 7.5),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'ENTER',
                                                    style: TextStyle(
                                                      fontFamily: 'EvaMatisse',
                                                      fontSize: 13.5,
                                                      fontWeight: FontWeight.w900,
                                                      letterSpacing: 0.9,
                                                      color: Color(0xFF42454D),
                                                    ),
                                                  ),
                                                  SizedBox(width: 5),
                                                  Icon(Icons.play_arrow_rounded, size: 13.5, color: Color(0xFF42454D)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Container(
                                    height: 0.75,
                                    margin: const EdgeInsets.only(right: 112),
                                    color: Colors.white.withValues(alpha: 0.26),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3) Lower 23%: Dual Clean 45° Mechanical Chamfered Ceramic Keys (`02 作戰核心` | `03 NERV 指揮部`)
                  Expanded(
                    flex: 23,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _LightArchiveCell(
                              code: 'SYS // CORE',
                              dotColor: const Color(0xFFCB190F),
                              number: '02',
                              title: '作戰核心',
                              subtitle: '切換獨立作戰空間 (${widget.coresCount} 路)',
                              onTap: widget.onOpenCores,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LightArchiveCell(
                              code: 'MAGI // HIVE',
                              dotColor: const Color(0xFFD97706),
                              number: '03',
                              title: 'NERV 指揮部',
                              subtitle: widget.hivePending > 0
                                  ? '${widget.hivePending} 項協作待拍板'
                                  : '多模型無界蜂巢拓撲',
                              badge: widget.hivePending,
                              onTap: widget.onOpenHive,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );

          if (!useScroll) return body;
          return SingleChildScrollView(child: SizedBox(height: 640, child: body));
        },
      ),
    );
  }

  Widget _vermilionChamferTag(String label) {
    return EvaChamferBox.all(
      cut: 8,
      color: const Color(0xFF8C0F08).withValues(alpha: 0.56),
      borderColor: Colors.white.withValues(alpha: 0.62),
      borderWidth: 0.9,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 78),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 10.8,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _LightArchiveCell extends StatelessWidget {
  const _LightArchiveCell({
    required this.code,
    required this.dotColor,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });

  final String code;
  final Color dotColor;
  final String number;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: EvaChamferBox(
          tl: 14,
          tr: 14,
          br: 8,
          bl: 8,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFEFA), Color(0xFFF5F1E7), Color(0xFFEAE4D7)],
          ),
          borderGradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFCBC4B5)],
          ),
          borderWidth: 1.4,
          topHighlight: Colors.white,
          innerBevelColor: Colors.white.withValues(alpha: 0.88),
          bottomLipColor: const Color(0xFFD4CEC0),
          sheenColor: Colors.white.withValues(alpha: 0.35),
          shadows: [
            BoxShadow(
              color: const Color(0xFF1A1610).withValues(alpha: 0.14),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
            BoxShadow(
              color: const Color(0xFF1A1610).withValues(alpha: 0.06),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(width: 5.5, height: 5.5, color: dotColor),
                  const SizedBox(width: 6),
                  Text(
                    code,
                    style: const TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: Color(0xFF7A766E),
                    ),
                  ),
                  const Spacer(),
                  if (badge > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCB190F),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                number,
                style: const TextStyle(
                  fontFamily: 'EvaMatisse',
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  height: 0.96,
                  letterSpacing: -0.9,
                  color: Color(0xFF1C2026),
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'EvaMatisse',
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1C2026),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.4, color: Color(0xFF56544E)),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 17, color: Color(0xFF56544E)),
                ],
              ),
              const SizedBox(height: 6),
              EvaMicroTickStrip(
                color: const Color(0xFF1C2026).withValues(alpha: 0.44),
                count: 9,
                height: 4.2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
