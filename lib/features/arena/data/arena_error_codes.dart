/// `code` ошибок Арены (F1, «Ошибки»). `program_changed` общий с отметкой дня —
/// он в `ApiErrorCodes.programChanged`.
///
/// TODO(arena): перенести в `ApiErrorCodes` при слиянии веток v1
/// (`docs/spec/decisions-arena.md`).
abstract final class ArenaErrorCodes {
  static const leaderboardNotFound = 'leaderboard_not_found';
  static const invalidScore = 'invalid_score';
  static const leaderboardLocked = 'leaderboard_locked';
  static const cannotReactOwnResult = 'cannot_react_own_result';
}
