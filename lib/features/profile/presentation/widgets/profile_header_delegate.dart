import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_header.dart';

/// Размеры [ProfileHeader] в прокрутке профиля: открыта вверху, сворачивается в
/// полосу, вытягивается, когда экран тянут вниз (подход Addicted Gym).
class ProfileHeaderDelegate extends SliverPersistentHeaderDelegate {
  const ProfileHeaderDelegate({
    required this.topInset,
    required this.emailHeight,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.avatarEnabled,
    this.onEditName,
  });

  /// Делегат с высотой строки почты под размер шрифта в системе.
  factory ProfileHeaderDelegate.measured(
    BuildContext context, {
    required String name,
    required String email,
    required String avatarUrl,
    required bool avatarEnabled,
    VoidCallback? onEditName,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: email, style: ProfileHeader.emailStyle(context)),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final emailHeight = painter.height;
    painter.dispose();

    return ProfileHeaderDelegate(
      topInset: MediaQuery.paddingOf(context).top,
      emailHeight: emailHeight,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      avatarEnabled: avatarEnabled,
      onEditName: onEditName,
    );
  }

  final double topInset;
  final double emailHeight;
  final String name;
  final String email;
  final String avatarUrl;
  final bool avatarEnabled;
  final VoidCallback? onEditName;

  @override
  double get maxExtent =>
      topInset +
      ProfileHeader.topGap +
      AppDimens.profileAvatar +
      ProfileHeader.nameGap +
      AppDimens.buttonHeightCompact +
      emailHeight +
      ProfileHeader.bottomGap;

  @override
  double get minExtent => topInset + kToolbarHeight;

  @override
  OverScrollHeaderStretchConfiguration get stretchConfiguration =>
      OverScrollHeaderStretchConfiguration();

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => LayoutBuilder(
    builder: (context, constraints) => ProfileHeader(
      progress: shrinkOffset / (maxExtent - minExtent),
      // Выше открытой — только пока её тянут вниз.
      stretch: math.max(0, constraints.maxHeight - maxExtent),
      topInset: topInset,
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      avatarEnabled: avatarEnabled,
      onEditName: onEditName,
    ),
  );

  @override
  bool shouldRebuild(ProfileHeaderDelegate old) =>
      topInset != old.topInset ||
      emailHeight != old.emailHeight ||
      name != old.name ||
      email != old.email ||
      avatarUrl != old.avatarUrl ||
      avatarEnabled != old.avatarEnabled ||
      (onEditName == null) != (old.onEditName == null);
}
