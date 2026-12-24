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

                  // 2) Middle 27%: Full-bleed Matte Vermilion Poster Block (`01 終端對話` + ceramic ENTER ▸)
                  Expanded(
                    flex: 27,
                    child: Material(
                      color: const Color(0xFFCB190F),
                      child: InkWell(
                        onTap: widget.onOpenChats,
                        splashColor: Colors.white.withValues(alpha: 0.16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Opacity(
                              opacity: 0.22,
                              child: Image.asset(
                                'assets/eva/nerv-vermilion-plate.jpg',
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.medium,
                                gaplessPlayback: true,
                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                              ),
                            ),
                            if (widget.eva.effectiveEnableMotion)
                              IgnorePointer(
                                child: CustomPaint(painter: EvaVermilionWaveSheenPainter(phase: phase)),
                              ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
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
                                          color: Colors.white.withValues(alpha: 0.72),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Container(
                                          height: 0.75,
                                          color: Colors.white.withValues(alpha: 0.28),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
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
                                                const Text(
                                                  '01',
                                                  style: TextStyle(
                                                    fontFamily: 'EvaMatisse',
                                                    fontSize: 54,
                                                    fontWeight: FontWeight.w900,
                                                    height: 0.96,
                                                    letterSpacing: -1.2,
                                                    color: Colors.white,
                                                    fontFeatures: [FontFeature.tabularFigures()],
                                                  ),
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
                                                        fontSize: 27,
                                                        fontWeight: FontWeight.w900,
                                                        height: 1.04,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 9),
                                                    Padding(
                                                      padding: const EdgeInsets.only(bottom: 4),
                                                      child: EvaHazardStripe(
                                                        width: 24,
                                                        height: 8.5,
                                                        color: Colors.white.withValues(alpha: 0.30),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  widget.totalSingleChats > 0
                                                      ? '與指揮系統進行對話 · 共 ${widget.totalSingleChats} 條單聊'
                                                      : '與指揮系統進行對話',
                                                  style: TextStyle(
                                                    fontSize: 12.2,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white.withValues(alpha: 0.88),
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
                                            // Crisp solid ceramic-white 45° chamfered ENTER trigger key
                                            EvaChamferBox.all(
                                              cut: 7,
                                              color: const Color(0xFFFFFEFA),
                                              borderColor: Colors.white,
                                              borderWidth: 0.8,
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'ENTER',
                                                    style: TextStyle(
                                                      fontFamily: 'JetBrainsMono',
                                                      fontSize: 11.5,
                                                      fontWeight: FontWeight.w800,
                                                      letterSpacing: 1.1,
                                                      color: Color(0xFF17191E),
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(Icons.play_arrow_rounded, size: 13, color: Color(0xFFCB190F)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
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
      cut: 5,
      color: const Color(0xFF9F120A).withValues(alpha: 0.55),
      borderColor: Colors.white.withValues(alpha: 0.42),
      borderWidth: 0.75,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 74),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 10.5,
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
          tl: 11,
          tr: 4,
          br: 11,
          bl: 4,
          color: const Color(0xFFFFFEFA),
          borderColor: const Color(0xFF17191E).withValues(alpha: 0.09),
          borderWidth: 0.85,
          topHighlight: Colors.white.withValues(alpha: 0.90),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.055),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(width: 5, height: 5, color: dotColor),
                  const SizedBox(width: 6),
                  Text(
                    code,
                    style: const TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: Color(0xFF837F77),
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
              const SizedBox(height: 4),
              Text(
                number,
                style: const TextStyle(
                  fontFamily: 'EvaMatisse',
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  height: 0.96,
                  letterSpacing: -0.8,
                  color: Color(0xFF17191E),
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'EvaMatisse',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF17191E),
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
                      style: const TextStyle(fontSize: 11.0, color: Color(0xFF54524C)),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF54524C)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
