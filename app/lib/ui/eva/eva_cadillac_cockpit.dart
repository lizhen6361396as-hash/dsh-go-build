import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/eva_ui_state.dart';
import '../common/pressable.dart';
import 'eva_cadillac_painters.dart';
import 'eva_console_widgets.dart' hide EvaSlantedEnergyBar;
import 'eva_tactical_kit.dart';
import 'eva_theme.dart';
import 'eva_visuals.dart';

/// Dark Mode Home (`屏 02 · v5` · GPT 86 PASS): Continuous Smoked OLED Cockpit.
/// - Same-family EVA 7-segment percentage readout + needle strictly locked to ONE real metric
///   (default: real Android BatteryManager level; tap to cycle Hive progress / Core link status;
///   renders "—" with zero fake jitter when unavailable).
/// - Borderless EOE/ROE Activity Limit 24H clock strip (`HH:MM:SS`) with real plugged-in
///   `INTERNAL / EXTERNAL` power status window and expandable `3.2:1` countdown & skin sheet.
/// - 45° mechanical chamfered OLED tactical entry keys (`01` crimson side bar + single chevron,
///   dimmed subtle borders on `02/03`).
class EvaCadillacCockpit extends StatefulWidget {
  const EvaCadillacCockpit({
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
    required this.onChangeClockSkin,
    required this.onToggleState,
    required this.onOpenDrawer,
    required this.onOpenChats,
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
  final ValueChanged<EvaClockSkin> onChangeClockSkin;
  final VoidCallback onToggleState;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenChats;
  final VoidCallback onOpenHive;
  final VoidCallback onOpenCores;
  final VoidCallback onOpenEngine;
  final VoidCallback onOpenGuard;
  final VoidCallback onOpenMemory;

  @override
  State<EvaCadillacCockpit> createState() => _EvaCadillacCockpitState();
}

class _EvaCadillacCockpitState extends State<EvaCadillacCockpit>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final AnimationController _bootCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  bool _appActive = true;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.eva.effectiveEnableMotion) {
      unawaited(_bootCtrl.forward());
      unawaited(_ctrl.repeat());
    } else {
      _bootCtrl.value = 1.0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EvaCadillacCockpit oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _syncTicker();
  }

  void _syncTicker() {
    final run = widget.eva.effectiveEnableMotion && _appActive && _tickerEnabled;
    if (run) {
      if (!_ctrl.isAnimating) unawaited(_ctrl.repeat());
      if (_bootCtrl.value < 1.0 && !_bootCtrl.isAnimating) unawaited(_bootCtrl.forward());
    } else {
      if (_ctrl.isAnimating) _ctrl.stop(canceled: false);
      if (_bootCtrl.isAnimating) _bootCtrl.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bootCtrl.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  ({double? percent, String metricEn, String metricZh}) _resolveMetric() {
    switch (widget.eva.gaugeMetric) {
      case 'hive':
        return (
          percent: widget.hiveProgressPercent,
          metricEn: 'HIVE PROGRESS',
          metricZh: '協作進度',
        );
      case 'health':
        return (
          percent: widget.connected ? 100.0 : 0.0,
          metricEn: 'CORE LINK',
          metricZh: widget.connected ? '核心在線' : '核心待命',
        );
      default:
        final isExt = widget.powerState.isExternalPower == true;
        return (
          percent: widget.powerState.level?.toDouble(),
          metricEn: isExt ? 'EXTERNAL POWER' : 'INTERNAL POWER',
          metricZh: isExt ? '外部電源' : '内部電源',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final (dialHeroImg, dialHeroAlign) = evaCadillacDialHeroProvider(widget.eva, cacheWidth: 720);
    final skin = parseEvaClockSkin(widget.eva.clockSkin);
    final metric = _resolveMetric();
    final targetNeedle = ((metric.percent ?? 0.0) / 100.0).clamp(0.0, 1.0);
    final readoutText = metric.percent == null ? '—' : '${metric.percent!.round()}%';
    final sevenSegColor = skin == EvaClockSkin.roe
        ? const Color(0xFFFF3A54)
        : const Color(0xFFFFB22E);

    return ColoredBox(
      color: const Color(0xFF06080C),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment(0, -0.58),
            colors: [Color(0xFF10151F), Color(0xFF06080C)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1) Cockpit Top Header + Brushed-Titanium Canopy Arch
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: widget.onToggleState,
                            child: Tooltip(
                              message: '一键切换至浅色画廊态',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'NERV // 02×00',
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 10.2,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.0,
                                      color: Color(0xFF8A94A8),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '指令終端',
                                        style: TextStyle(
                                          fontFamily: 'EvaMatisse',
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          height: 1.04,
                                          letterSpacing: 0.4,
                                          color: widget.tokens.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      EvaHazardStripe(width: 22, height: 10, color: widget.tokens.accentPrimary),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.16),
                                            width: 0.7,
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.swap_horiz_rounded, size: 12, color: Color(0xFFFFB32B)),
                                            SizedBox(width: 2),
                                            Text(
                                              '画廊',
                                              style: TextStyle(
                                                fontSize: 10.2,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFE6EAF2),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Tooltip(
                          message: '打开指挥抽屉与设置',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: widget.onOpenDrawer,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Image.asset(
                                'assets/eva/nerv-emblem.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                                gaplessPlayback: true,
                                errorBuilder: (_, _, _) =>
                                    Icon(Icons.tune_rounded, size: 22, color: widget.tokens.accentPrimary),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // 2) Dual-Pilot Circular Gauge: 7-segment readout + needle strictly locked to ONE real metric
                    AnimatedBuilder(
                      animation: Listenable.merge([_ctrl, _bootCtrl]),
                      builder: (context, _) {
                        final phase = _ctrl.value;
                        final bt = _bootCtrl.value;
                        final normNeedle = bt < 1.0
                            ? (bt < 0.55
                                  ? Curves.easeOutCubic.transform(bt / 0.55) * 0.96
                                  : 0.96 +
                                        (targetNeedle - 0.96) *
                                            Curves.easeInOutCubic.transform((bt - 0.55) / 0.45))
                            : targetNeedle;
                        return RepaintBoundary(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.onCycleGaugeMetric,
                                child: SizedBox(
                                  height: 256,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (widget.eva.effectiveShowScene)
                                        Positioned(
                                          top: 14,
                                          child: SizedBox(
                                            width: 200,
                                            height: 200,
                                            child: ShaderMask(
                                              shaderCallback: (rect) => const RadialGradient(
                                                radius: 0.50,
                                                colors: [Colors.white, Colors.white, Colors.transparent],
                                                stops: [0.0, 0.70, 0.98],
                                              ).createShader(rect),
                                              blendMode: BlendMode.dstIn,
                                              child: ShaderMask(
                                                shaderCallback: (rect) => const LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [Colors.white, Colors.white, Colors.transparent],
                                                  stops: [0.0, 0.72, 0.96],
                                                ).createShader(rect),
                                                blendMode: BlendMode.dstIn,
                                                child: ClipOval(
                                                  child: Image(
                                                    image: dialHeroImg,
                                                    fit: BoxFit.cover,
                                                    alignment: dialHeroAlign,
                                                    gaplessPlayback: true,
                                                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      Positioned.fill(
                                        child: CustomPaint(
                                          painter: EvaCadillacTachometerPainter(
                                            phase: phase,
                                            normNeedle: normNeedle,
                                          ),
                                        ),
                                      ),
                                      // Same-family 7-segment percentage (smaller & thinner glow) + real semantic tag
                                      Positioned(
                                        bottom: 4,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            EvaSevenSegmentText(
                                              text: readoutText,
                                              digitHeight: 35,
                                              skin: skin,
                                              overrideLitColor: sevenSegColor,
                                              glowScale: 0.92,
                                              showGhostSegments: false,
                                              semanticsLabel: '${metric.metricZh} $readoutText',
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${metric.metricEn} · ${metric.metricZh}',
                                              style: const TextStyle(
                                                fontFamily: 'JetBrainsMono',
                                                fontSize: 9.2,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.7,
                                                color: Color(0xFF7D8798),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: EvaAgyWingPod(
                                      runningAgy: widget.runningAgy,
                                      phase: phase,
                                      onTap: widget.onOpenGuard,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: EvaMagiWingPod(
                                      pending: widget.hivePending,
                                      phase: phase,
                                      onTap: widget.onOpenHive,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // 3) Borderless Activity Limit 24H Clock Strip (real INTERNAL/EXTERNAL power + tap to expand)
                    EvaActivityClockStrip(
                      skin: skin,
                      isExternalPower: widget.powerState.isExternalPower,
                      onTapExpand: () {
                        unawaited(
                          showModalBottomSheet<void>(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (_) => EvaClockExpandedSheet(
                              initialSkin: skin,
                              isExternalPower: widget.powerState.isExternalPower,
                              onSkinChanged: widget.onChangeClockSkin,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // 4) Entry-Plug 45° Mechanical Chamfered Tactical Keys (GPT closing rule: clean, zero clutter)
                    _CockpitActionKey(
                      number: '01',
                      title: '終端對話',
                      subtitle: widget.totalSingleChats > 0
                          ? 'TERMINAL // ${widget.totalSingleChats} 條活躍會話'
                          : 'TERMINAL // LINK READY',
                      bladeColor: const Color(0xFFFF2345),
                      numberColor: const Color(0xFFFF2345),
                      onTap: widget.onOpenChats,
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _CockpitCompactSplitKey(
                            code: 'UNIT // CORE',
                            number: '02',
                            title: '作戰核心',
                            accentColor: const Color(0xFF7DD3FC),
                            onTap: widget.onOpenCores,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _CockpitCompactSplitKey(
                            code: 'MAGI // HIVE',
                            number: '03',
                            title: 'NERV 指揮部',
                            accentColor: const Color(0xFFFFB32B),
                            badge: widget.hivePending,
                            onTap: widget.onOpenHive,
                          ),
                        ),
                      ],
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
}

class _CockpitActionKey extends StatelessWidget {
  const _CockpitActionKey({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.bladeColor,
    required this.numberColor,
    required this.onTap,
  });

  final String number;
  final String title;
  final String subtitle;
  final Color bladeColor;
  final Color numberColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: EvaChamferBox(
          tl: 4,
          tr: 14,
          br: 14,
          bl: 4,
          leftSlant: 15,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1C222E), Color(0xFF0E1219), Color(0xFF090B10)],
          ),
          borderGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6B778C), Color(0xFF2B3242), Color(0xFF475166)],
          ),
          borderWidth: 1.2,
          topHighlight: const Color(0xFFDCE6FA).withValues(alpha: 0.42),
          innerBevelColor: Colors.white.withValues(alpha: 0.08),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
          padding: EdgeInsets.zero,
          child: Stack(
            children: [
              // Authentic warm crimson bloom radiating right from the glowing entry-plug bar
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 82,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          bladeColor.withValues(alpha: 0.24),
                          bladeColor.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 9, 14, 9),
                child: Row(
                  children: [
                    // 45° slanted entry-plug glowing crimson energy bar (1:1 velon-02-dark-cockpit-v5.png)
                    EvaSlantedEnergyBar(color: bladeColor, width: 22, height: 46),
                    const SizedBox(width: 10),
                    Text(
                      number,
                      style: TextStyle(
                        fontFamily: 'EvaMatisse',
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                        color: numberColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'EvaMatisse',
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFF6F7FA),
                            ),
                          ),
                          const SizedBox(height: 1.5),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.2,
                              letterSpacing: 0.65,
                              color: Color(0xFF7B8598),
                            ),
                          ),
                        ],
                      ),
                    ),
                    EvaMicroTickStrip(
                      color: const Color(0xFF8A98B0).withValues(alpha: 0.56),
                      count: 5,
                      height: 8.5,
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.keyboard_double_arrow_right_rounded, size: 24, color: bladeColor),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CockpitCompactSplitKey extends StatelessWidget {
  const _CockpitCompactSplitKey({
    required this.code,
    required this.number,
    required this.title,
    required this.accentColor,
    required this.onTap,
    this.badge = 0,
  });

  final String code;
  final String number;
  final String title;
  final Color accentColor;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: EvaChamferBox(
          tl: 8,
          tr: 16,
          br: 16,
          bl: 8,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF171D28), Color(0xFF0C1017), Color(0xFF080A0F)],
          ),
          borderGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5A6578), Color(0xFF262D3B), Color(0xFF3F485A)],
          ),
          borderWidth: 1.15,
          topHighlight: const Color(0xFFD6E2F7).withValues(alpha: 0.34),
          innerBevelColor: Colors.white.withValues(alpha: 0.06),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.48),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    code,
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 8.8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: accentColor.withValues(alpha: 0.80),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 4.8,
                    height: 4.8,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: accentColor.withValues(alpha: 0.6), blurRadius: 4),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (badge > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF2345),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    number,
                    style: const TextStyle(
                      fontFamily: 'EvaMatisse',
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      color: Color(0xFFF6F7FA),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'EvaMatisse',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFF3F4F6),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: accentColor),
                ],
              ),
              const SizedBox(height: 7),
              EvaMicroTickStrip(color: accentColor.withValues(alpha: 0.62), count: 11, height: 4.0),
            ],
          ),
        ),
      ),
    );
  }
}
