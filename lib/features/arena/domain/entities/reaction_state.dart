/// Ответ `PUT` / `DELETE …/reaction`.
class ReactionState {
  const ReactionState({required this.reactionsCount, required this.reactedByMe});

  final int reactionsCount;
  final bool reactedByMe;
}

/// Причина жалобы на строку рейтинга (R-1.18).
enum ArenaReportReason {
  inappropriateName('inappropriate_name'),
  inappropriateAvatar('inappropriate_avatar'),
  fakeResult('fake_result'),
  other('other');

  const ArenaReportReason(this.wire);

  final String wire;
}
