import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/debug_logs_entry.dart';
import 'package:mentorix_app/core/widgets/debug_samples_entry.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Шапка профиля клиента (S-25), как в Addicted Gym: открыта — крупный аватар, имя
/// (нажимается — изменение имени) и почта; при прокрутке аватар уменьшается и
/// уходит, а имя встаёт в середину обычной полосы. Потянуть вниз — аватар растёт за
/// пальцем.
///
/// Рисуется из [progress] — от открытой (0) до свёрнутой (1) — и [stretch], на
/// сколько её вытянули сверх открытой. Их считает `ProfileHeaderDelegate`.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.progress,
    required this.stretch,
    required this.topInset,
    required this.name,
    required this.email,
    this.avatarUrl = '',
    this.avatarEnabled = true,
    this.onEditName,
  });

  final double progress;
  final double stretch;
  final double topInset;

  /// Имя как есть; пустое — «Не указано».
  final String name;
  final String email;
  final String avatarUrl;
  final bool avatarEnabled;
  final VoidCallback? onEditName;

  /// Отступы открытой шапки: над аватаром, до имени и под почтой.
  static const topGap = AppSpacing.lg;
  static const nameGap = AppSpacing.xs;
  static const bottomGap = AppSpacing.lg;

  static TextStyle nameStyle(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!;

  static TextStyle emailStyle(BuildContext context) => Theme.of(
    context,
  ).textTheme.bodySmall!.copyWith(color: context.themeExt.mutedForeground);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final theme = Theme.of(context);
    final t = progress.clamp(0.0, 1.0);

    // Вытягивание растит аватар на четверть размера за каждые 100 pt.
    final grow = 1 + stretch / 400;
    final avatarTop = topInset + topGap + stretch * 0.35 - 30 * t;
    // Аватар исчезает раньше, чем доедет до полосы, почта — раньше, чем на неё
    // наедет имя.
    final avatarOpacity = (1 - (t - 0.35) / 0.4).clamp(0.0, 1.0);
    final detailsOpacity = (1 - t * 2.5).clamp(0.0, 1.0);

    const nameBox = AppDimens.buttonHeightCompact;
    final openNameTop =
        topInset +
        topGap +
        AppDimens.profileAvatar * grow +
        nameGap +
        stretch * 0.35;
    final barNameTop = topInset + (kToolbarHeight - nameBox) / 2;
    final nameTop = openNameTop + (barNameTop - openNameTop) * t;
    final openStyle = nameStyle(context);
    final barSize =
        theme.appBarTheme.titleTextStyle?.fontSize ?? openStyle.fontSize!;
    final nameScale = 1 + (barSize / openStyle.fontSize! - 1) * t;

    final shownName = name.trim().isEmpty ? l10n.profileValueEmpty : name;
    // Место карандаша есть и слева, иначе имя стояло бы не по центру.
    const pencilSpace = AppDimens.iconMd + AppSpacing.xs;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.background,
          border: Border(
            bottom: BorderSide(
              color: tokens.border.withValues(alpha: tokens.border.a * t),
            ),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Погасший аватар остаётся в дереве: иначе фото при каждом
            // возврате наверх читалось бы заново и мигало.
            Positioned(
              top: avatarTop,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: t > 0.5,
                child: Opacity(
                  opacity: avatarOpacity,
                  child: Transform.scale(
                    scale: grow * (1 - 0.6 * t),
                    alignment: Alignment.topCenter,
                    child: Center(
                      child: ProfileAvatar(
                        name: name,
                        avatarUrl: avatarUrl,
                        enabled: avatarEnabled,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: nameTop + nameBox,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: Opacity(
                opacity: detailsOpacity,
                child: Text(
                  email,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: emailStyle(context),
                ),
              ),
            ),
            Positioned(
              top: nameTop,
              left: AppDimens.buttonHeightMd,
              right: AppDimens.buttonHeightMd,
              height: nameBox,
              child: Transform.scale(
                scale: nameScale,
                child: Center(
                  child: DebugLogsEntry(
                    child: Semantics(
                      header: true,
                      button: onEditName != null,
                      hint: l10n.profileNameEditAction,
                      child: InkWell(
                        onTap: onEditName,
                        child: SizedBox(
                          height: nameBox,
                          // Длинное имя уменьшается, а не обрезается.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(width: pencilSpace),
                                Text(shownName, maxLines: 1, style: openStyle),
                                SizedBox(
                                  width: pencilSpace,
                                  child: onEditName == null
                                      ? null
                                      : Align(
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: Opacity(
                                            opacity: detailsOpacity,
                                            child: Icon(
                                              Icons.edit_outlined,
                                              size: AppDimens.iconMd,
                                              color: tokens.mutedForeground,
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
                  ),
                ),
              ),
            ),
            // Образцы ответов API — только в debug.
            Positioned(
              top: topInset,
              right: 0,
              height: kToolbarHeight,
              child: const Center(child: DebugSamplesEntry()),
            ),
          ],
        ),
      ),
    );
  }
}
