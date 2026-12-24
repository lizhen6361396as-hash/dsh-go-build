import 'dart:async';

import 'package:dsh_client/dsh_client.dart' show AgentLiveSession;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feel/feel.dart';
import '../../l10n/l10n.dart';
import '../../state/agent_live_state.dart';
import '../../state/eva_ui_state.dart';
import '../../state/hive_state.dart';
import '../hive/hive_bits.dart' show hiveAgo, hiveEventListed, hiveEventText, roomStatus;
import '../hive/hive_front.dart';
import '../hive/new_room_sheet.dart';
import '../hive/room_page.dart';
import 'eva_console_widgets.dart';
import 'eva_hive_canvas.dart';
import 'eva_liquid_glass.dart';
import 'eva_tactical_kit.dart';
import 'eva_theme.dart';

/// Tab 2 (`03 NERV 指揮部`): 1:1 Unit-03 × EVA Ceramic/OLED Fusion
/// (faithful to velon-06a-hive-light-v2.png & velon-06b-hive-dark-v3.png).
/// - Clean `03 NERV 指揮部 //// [MAGI·03] [AGY 0/1]` header + sleek `[icon] 模型` pill.
/// - Borderless Unit-03 hexagonal honeycomb directly beneath the crimson hairline (ZERO extra wrapper bar).
/// - Real-time 1-hour amber→vermilion activity sparkline (`最近 1 小时`).
/// - Crisp 2-column Unit-03 room cards (title + official icons + segmented pill bar + 1-line status).
/// - Frameless transparent cross-room live activity timeline at the bottom.
class EvaHiveTab extends ConsumerStatefulWidget {
  const EvaHiveTab({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  ConsumerState<EvaHiveTab> createState() => _EvaHiveTabState();
}

class _EvaHiveTabState extends ConsumerState<EvaHiveTab> {
  String? _selectedCellId;

  Future<void> _createRoom() async {
    Feel.tick();
    final roomId = await showNewRoomSheet(context);
    if (!mounted || roomId == null) return;
    unawaited(Navigator.of(context).push(RoomPage.route(roomId)));
  }

  void _openRoom(String roomId) {
    Feel.tick();
    unawaited(Navigator.of(context).push(RoomPage.route(roomId)));
  }

  void _onTapCell(HiveCell cell, HiveModel model) {
    Feel.tick();
    setState(() => _selectedCellId = cell.id);
    if (cell.room != null && model.rooms.any((r) => r.id == cell.room)) {
      _openRoom(cell.room!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eva = ref.watch(evaUiProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tokens = EvaThemeTokens.resolve(eva.character, isDark: isDark, pack: eva.activePack);
    final pal = EvaHivePalette(tokens: tokens, standard: eva.isStandard);
    final model = ref.watch(hiveProvider);
    final liveAgents = ref.watch(agentLiveProvider).value ?? const <AgentLiveSession>[];
    final runningAgy = liveAgents.where((a) => a.backendId == 'acp:agy' && a.status == 'running').length;
    final topPad = MediaQuery.paddingOf(context).top;
    final now = DateTime.now().millisecondsSinceEpoch;

    final deviceCount = model.devices.isEmpty ? 1 : model.devices.length;
    final agentCells = model.cells.values.where((c) => !c.isYou).toList();
    final busyCount = agentCells.where((c) => c.busy).length;
    final rooms = [...model.rooms]..sort((a, b) => b.last.compareTo(a.last));
    final recentEvents = model.events.where(hiveEventListed).toList().reversed.take(8).toList();

    final cardFill = isDark ? const Color(0xFF0D1118) : const Color(0xFFFFFEFA);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : const Color(0xFF17191E).withValues(alpha: 0.08);

    return HiveInFront(
      child: Container(
        color: tokens.canvasBg,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 28),
          children: [
            // 1) Exact 03 NERV 指揮部 Header (velon-06a-hive-light-v2 / 06b-dark-v3)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '03',
                  style: TextStyle(
                    fontFamily: 'EvaMatisse',
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    height: 0.96,
                    letterSpacing: -1.0,
                    color: tokens.accentPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Container(
                    width: 1.0,
                    height: 24,
                    color: tokens.accentPrimary.withValues(alpha: 0.55),
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          eva.isStandard ? '多模型協作' : 'NERV 指揮部',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'EvaMatisse',
                            fontSize: 22.5,
                            fontWeight: FontWeight.w900,
                            color: pal.textPrimary,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      EvaHazardStripe(
                        width: 24,
                        height: 10,
                        color: tokens.accentPrimary.withValues(alpha: isDark ? 0.85 : 0.30),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                EvaHeaderActionPill(
                  isDark: isDark,
                  icon: Icons.hub_outlined,
                  label: '模型',
                  dotColor: busyCount > 0 ? pal.amber : null,
                  onTap: widget.onOpenDrawer,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$deviceCount 台设备 · ${agentCells.length} 个模型节点 · $busyCount 个在忙',
                  style: TextStyle(fontSize: 12, color: pal.textSecondary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: pal.amber.withValues(alpha: isDark ? 0.16 : 0.12),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: pal.amber.withValues(alpha: isDark ? 0.34 : 0.28),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    'MAGI · 03',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9.8,
                      fontWeight: FontWeight.w700,
                      color: pal.amber,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: pal.nervGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'AGY $runningAgy/1',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10.2,
                        fontWeight: FontWeight.w600,
                        color: pal.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 9),
            Container(
              height: 1.1,
              color: tokens.accentPrimary.withValues(alpha: isDark ? 0.72 : 0.58),
            ),

            // 2) Borderless Unit-03 Hexagonal Honeycomb directly below hairline (NO extra text bar!)
            const SizedBox(height: 6),
            EvaHiveHexCanvas(
              model: model,
              pal: pal,
              selectedCellId: _selectedCellId,
              enableMotion: eva.effectiveEnableMotion,
              onTapCell: (cell) => _onTapCell(cell, model),
            ),

            // 3) Frameless 1-hour Activity Pulse Bar (`最近 1 小时`)
            const SizedBox(height: 4),
            _HiveActivityPulseStrip(
              events: model.events,
              now: now,
              pal: pal,
            ),

            // 4) Unit-03 Two-Column Room Cards (1:1 velon-06a/06b)
            const SizedBox(height: 12),
            if (rooms.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                decoration: BoxDecoration(
                  color: cardFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder, width: 0.85),
                ),
                child: Column(
                  children: [
                    Text(
                      '蜂巢待命中 · 暂无协作群',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: pal.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '拉上 Antigravity、DeepSeek、OpenCode 或 Claude 并行协作与评审。',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: pal.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.accentPrimary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => unawaited(_createRoom()),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text('发起协作群'),
                    ),
                  ],
                ),
              )
            else ...[
              for (int i = 0; i < rooms.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Unit03RoomCard(
                          room: rooms[i],
                          model: model,
                          now: now,
                          pal: pal,
                          cardFill: cardFill,
                          cardBorder: cardBorder,
                          onTap: () => _openRoom(rooms[i].id),
                        ),
                      ),
                      if (i + 1 < rooms.length) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Unit03RoomCard(
                            room: rooms[i + 1],
                            model: model,
                            now: now,
                            pal: pal,
                            cardFill: cardFill,
                            cardBorder: cardBorder,
                            onTap: () => _openRoom(rooms[i + 1].id),
                          ),
                        ),
                      ] else if (rooms.length > 1) ...[
                        const SizedBox(width: 10),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.accentPrimary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  ),
                  onPressed: () => unawaited(_createRoom()),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('新建协作群', style: TextStyle(fontSize: 12.2, fontWeight: FontWeight.w600)),
                ),
              ),
            ],

            // 5) Frameless Transparent Live Activity Feed (`[icon] › [icon] headline   time`)
            if (recentEvents.isNotEmpty) ...[
              const SizedBox(height: 6),
              for (int i = 0; i < recentEvents.length; i++) ...[
                _FramelessFeedRow(
                  event: recentEvents[i],
                  model: model,
                  l10n: l10n,
                  now: now,
                  pal: pal,
                  onTap: recentEvents[i].room == null ? null : () => _openRoom(recentEvents[i].room!),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Real-time 1-hour amber→vermilion activity sparkline (1:1 velon-06a/06b).
class _HiveActivityPulseStrip extends StatelessWidget {
  const _HiveActivityPulseStrip({
    required this.events,
    required this.now,
    required this.pal,
  });

  final List<HiveEvent> events;
  final int now;
  final EvaHivePalette pal;

  @override
  Widget build(BuildContext context) {
    const bins = 24;
    const spanMs = 3600 * 1000;
    final counts = List<int>.filled(bins, 0);
    for (final e in events) {
      final age = now - e.time;
      if (age < 0 || age > spanMs) continue;
      final idx = (((spanMs - age) / spanMs) * bins).floor().clamp(0, bins - 1);
      counts[idx]++;
    }
    final peak = counts.fold<int>(0, (a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: SizedBox(
              height: 28,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < bins; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: FractionallySizedBox(
                        heightFactor: peak == 0
                            ? (i % 5 == 2 ? 0.30 : 0.16)
                            : (0.16 + 0.84 * (counts[i] / peak)).clamp(0.16, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            color: i >= bins - 5
                                ? pal.accent.withValues(alpha: pal.isDark ? 0.90 : 0.80)
                                : pal.amber.withValues(alpha: pal.isDark ? 0.86 : 0.78),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '最近 1 小时',
            style: TextStyle(fontSize: 11.4, color: pal.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Exact Unit-03 × EVA room card matching velon-06a-hive-light-v2 / velon-06b-hive-dark-v3.
class _Unit03RoomCard extends StatelessWidget {
  const _Unit03RoomCard({
    required this.room,
    required this.model,
    required this.now,
    required this.pal,
    required this.cardFill,
    required this.cardBorder,
    required this.onTap,
  });

  final HiveRoom room;
  final HiveModel model;
  final int now;
  final EvaHivePalette pal;
  final Color cardFill;
  final Color cardBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tasks = room.view.tasks.values.toList();
    final seats = room.view.seats.values.toList();
    final (statusLine, isUrgent) = roomStatus(l10n, room, model, now);
    final hasQuestion = room.question != null || isUrgent;
    final displayStatus = statusLine.trim().isNotEmpty
        ? statusLine.trim()
        : (room.finished ? '全部已完成' : '${seats.length} 个模型就绪');

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: cardFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasQuestion
                ? pal.nervRed.withValues(alpha: pal.isDark ? 0.36 : 0.24)
                : cardBorder,
            width: 0.9,
          ),
          boxShadow: pal.isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.035),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          room.view.title.isNotEmpty ? room.view.title : '协作群',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: pal.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final seat in seats.take(3))
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: EvaModelBrandIcon(
                                kind: seat.agent,
                                size: 20,
                                showBg: false,
                                isDark: pal.isDark,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  EvaSegmentedProgress(tasks: tasks, pal: pal, height: 5.5),
                  const SizedBox(height: 10),
                  Text(
                    displayStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.2,
                      fontWeight: hasQuestion ? FontWeight.w600 : FontWeight.w500,
                      color: hasQuestion ? pal.nervRed : pal.textSecondary,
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

class _FramelessFeedRow extends StatelessWidget {
  const _FramelessFeedRow({
    required this.event,
    required this.model,
    required this.l10n,
    required this.now,
    required this.pal,
    this.onTap,
  });

  final HiveEvent event;
  final HiveModel model;
  final L10n l10n;
  final int now;
  final EvaHivePalette pal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fromCell = model.who(event.from);
    final toId = event.to.isNotEmpty ? event.to.first : null;
    final toCell = toId == null ? null : model.who(toId);
    final text = hiveEventText(l10n, event);
    final timeStr = hiveAgo(l10n, event.time, now);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _miniIcon(fromCell?.agent ?? event.from),
            if (toCell != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_right_rounded, size: 13, color: pal.textMuted),
              ),
              _miniIcon(toCell.agent),
            ],
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.8, height: 1.35, color: pal.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              timeStr,
              style: TextStyle(fontSize: 11.2, color: pal.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniIcon(String agent) {
    if (agent == HiveCell.you) {
      return Icon(
        Icons.person_outline_rounded,
        size: 18,
        color: pal.isDark ? const Color(0xFFD0D7E4) : const Color(0xFF475569),
      );
    }
    return EvaModelBrandIcon(kind: agent, size: 20, showBg: false, isDark: pal.isDark);
  }
}
