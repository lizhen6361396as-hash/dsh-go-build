import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/eva_ui_state.dart';
import 'eva_liquid_glass.dart';
import 'eva_theme.dart';
import 'eva_visuals.dart';

/// Compact single integrated console button above the chat composer (replaces 4 stacked
/// status/context/activity/plugin bars so the chat wallpaper stays clean and unobstructed).
class EvaComposerHubButton extends StatelessWidget {
  const EvaComposerHubButton({
    super.key,
    required this.tokens,
    required this.running,
    required this.onTap,
    this.contextFraction,
    this.hasAlert = false,
    this.statusLabel,
    this.trailing,
  });

  final EvaThemeTokens tokens;
  final bool running;
  final VoidCallback onTap;
  final double? contextFraction;
  final bool hasAlert;
  final String? statusLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = tokens.isDark;
    final pct = contextFraction == null ? null : (contextFraction!.clamp(0.0, 1.0) * 100).round();
    final dotColor = running
        ? tokens.accentPrimary
        : hasAlert
        ? tokens.semanticWarning
        : (contextFraction != null && contextFraction! >= 0.80)
        ? tokens.semanticDanger
        : (contextFraction != null && contextFraction! >= 0.60)
        ? tokens.semanticWarning
        : tokens.semanticSuccess;

    final labelParts = <String>[
      statusLabel ?? (running ? '推演中' : '控制台'),
      if (pct != null) '$pct%',
    ];

    final bg = isDark
        ? const Color(0xFF111520).withValues(alpha: 0.78)
        : const Color(0xFFFDFBF6).withValues(alpha: 0.84);
    final border = running || hasAlert
        ? dotColor.withValues(alpha: isDark ? 0.56 : 0.42)
        : (isDark ? Colors.white.withValues(alpha: 0.14) : const Color(0xFF17191E).withValues(alpha: 0.14));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 30,
              padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: border, width: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      boxShadow: running
                          ? [BoxShadow(color: dotColor.withValues(alpha: 0.65), blurRadius: 5)]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    labelParts.join(' · '),
                    style: TextStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      color: tokens.textPrimary,
                    ),
                  ),
                  if (hasAlert) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.priority_high_rounded, size: 12.5, color: tokens.semanticWarning),
                  ],
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_up_rounded, size: 16, color: tokens.textSecondary),
                ],
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 6),
          trailing!,
        ],
      ],
    );
  }
}

/// Opens the unified EVA Chat Console Sheet holding all compacted composer controls:
/// live run status, thinking activity, context usage & compact, plugin strip/capsules,
/// permission controls, and quick "继续" / queue / steer actions.
Future<void> showEvaComposerHubSheet(
  BuildContext context, {
  required EvaThemeTokens tokens,
  required WidgetBuilder bodyBuilder,
}) {
  final isDark = tokens.isDark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF10141E).withValues(alpha: 0.96)
              : const Color(0xFFFAF7F0).withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.14) : const Color(0xFF17191E).withValues(alpha: 0.12),
            width: 0.95,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.16),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.72),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: tokens.textMuted.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 17, color: tokens.accentPrimary),
                    const SizedBox(width: 7),
                    Text(
                      '会话控制台',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      icon: Icon(Icons.close_rounded, size: 18, color: tokens.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                bodyBuilder(sheetCtx),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Reusable section heading inside [showEvaComposerHubSheet].
class EvaHubSection extends StatelessWidget {
  const EvaHubSection({
    super.key,
    required this.tokens,
    required this.title,
    required this.child,
  });

  final EvaThemeTokens tokens;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.2,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: tokens.textSecondary,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Convenience status summary chip row for the hub sheet (wraps EvaRunStatusChip + ContextRing).
class EvaHubStatusWrap extends StatelessWidget {
  const EvaHubStatusWrap({
    super.key,
    required this.evaState,
    required this.tokens,
    this.mood,
    this.contextFraction,
    this.onOpenUsage,
    this.extra = const [],
  });

  final EvaUiState evaState;
  final EvaThemeTokens tokens;
  final EvaExpressionMood? mood;
  final double? contextFraction;
  final VoidCallback? onOpenUsage;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (mood != null) EvaRunStatusChip(state: evaState, mood: mood!),
        if (contextFraction != null && onOpenUsage != null)
          EvaContextUsageRing(
            fraction: contextFraction!,
            tokens: tokens,
            onTap: onOpenUsage!,
          ),
        ...extra,
      ],
    );
  }
}
