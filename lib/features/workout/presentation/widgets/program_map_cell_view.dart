import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/presentation/program_map.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/dashed_border_painter.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Клетка карты программы (R-10.5): сделано — lime с датой, отдых — пунктир,
/// далее — синяя рамка, впереди — «Д3»; 🏆 — в дне Арена, 📝 — заметка тренера
/// в дне отдыха. Подпись для VoiceOver/TalkBack — словами (MOB-10.5).
class ProgramMapCellView extends StatelessWidget {
  const ProgramMapCellView({super.key, required this.cell, this.onTap});

  static const height = 30.0;

  final ProgramMapCell cell;

  /// `null` — клетка не нажимается (нет дня, нет ключа, отдых без заметки).
  final VoidCallback? onTap;

  String _semantics(AppLocalizations l10n) {
    final parts = [l10n.programMapCellLabel(cell.weekNumber, cell.dayNumber)];
    final at = cell.completedAt;
    switch (cell.kind) {
      case ProgramMapCellKind.done:
        parts.add(
          at == null
              ? l10n.programMapCellDoneNoDate
              : l10n.programMapCellDone(
                  DateFormat.MMMMd(l10n.localeName).format(at.toLocal()),
                ),
        );
      case ProgramMapCellKind.next:
        parts.add(l10n.programMapCellNext);
      case ProgramMapCellKind.rest:
        parts.add(l10n.programMapCellRest);
      case ProgramMapCellKind.todo:
      case ProgramMapCellKind.empty:
        break;
    }
    if (cell.hasArena) parts.add(l10n.programMapCellArena);
    if (cell.hasNote) parts.add(l10n.programMapCellNote);
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    if (cell.kind == ProgramMapCellKind.empty) {
      return const SizedBox(height: height);
    }

    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = context.themeExt.brand;
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final radius = BorderRadius.circular(AppRadii.component);
    final at = cell.completedAt;

    final (Color? fill, BoxBorder? border, String text, Color textColor) =
        switch (cell.kind) {
          ProgramMapCellKind.done => (
            palette.success.withValues(alpha: AppOpacity.medium),
            null,
            at == null ? '✓' : DateFormat.Md(l10n.localeName).format(at.toLocal()),
            palette.successText,
          ),
          ProgramMapCellKind.next => (
            null,
            Border.all(color: palette.sky, width: AppDimens.borderEmphasis),
            l10n.programMapNext,
            palette.skyText,
          ),
          ProgramMapCellKind.todo => (
            tokens.muted,
            null,
            l10n.programMapDayShort(cell.dayNumber),
            tokens.mutedForeground,
          ),
          ProgramMapCellKind.rest || ProgramMapCellKind.empty => (
            null,
            null,
            '',
            tokens.mutedForeground,
          ),
        };

    Widget box = DecoratedBox(
      decoration: BoxDecoration(color: fill, border: border, borderRadius: radius),
      child: SizedBox(
        height: height,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapMicro),
              child: Text(text, maxLines: 1, style: style?.copyWith(color: textColor)),
            ),
          ),
        ),
      ),
    );
    if (cell.kind == ProgramMapCellKind.rest) {
      box = CustomPaint(
        painter: DashedBorderPainter(color: tokens.border, radius: AppRadii.component),
        child: box,
      );
    }

    final badge = cell.hasArena ? '🏆' : (cell.hasNote ? '📝' : null);

    return Semantics(
      button: onTap != null,
      label: _semantics(l10n),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              box,
              if (badge != null)
                PositionedDirectional(
                  top: -6,
                  end: -5,
                  child: ExcludeSemantics(
                    child: Text(badge, style: style?.copyWith(height: AppDimens.lineHeightSolid)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
